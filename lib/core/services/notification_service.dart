// lib/core/services/notification_service.dart

import 'dart:convert';

import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_bookings_page.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_my_reviews_screen.dart';
import 'package:barberpro/features/bookings_client/presentation/screens/client_bookings_page.dart';
import 'package:barberpro/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:barberpro/main.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    FirebaseMessaging.instance,
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );
});

// Yangi bildirishnoma kelganini UI'ga bildirish uchun
final newNotificationProvider = StateProvider<RemoteMessage?>((ref) => null);

class NotificationService {
  final FirebaseMessaging _fcm;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();

  NotificationService(this._fcm, this._db, this._auth);

  Future<void> initNotifications(WidgetRef ref) async {
    await _fcm.requestPermission();
    await _initLocalNotifications();

    final token = await _fcm.getToken();
    if (token != null) {
      await saveTokenToDatabase(token);
    }
    _fcm.onTokenRefresh.listen(saveTokenToDatabase);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // Ilova ochiq bo'lganda
      _showLocalNotification(message);
      // UI'ni yangilash uchun provider'ni o'zgartiramiz
      ref.read(newNotificationProvider.notifier).state = message;
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      // Ilova fonda bo'lganda bosilsa
      _handleMessageNavigation(message.data);
    });

    // Ilova yopiq holatdan ochilganda
    _fcm.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        _handleMessageNavigation(message.data);
      }
    });
  }

  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings initializationSettingsIOS = DarwinInitializationSettings();
    const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid, iOS: initializationSettingsIOS);

    await _localNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload != null) {
          final data = jsonDecode(response.payload!) as Map<String, dynamic>;
          _handleMessageNavigation(data);
        }
      },
    );
  }

  void _showLocalNotification(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'barber_pro_channel_id', // Unikal ID
      'Barber Pro Notifications',
      channelDescription: 'Barber Pro ilovasi uchun bildirishnomalar',
      importance: Importance.max,
      priority: Priority.high,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    final NotificationDetails notificationDetails = NotificationDetails(android: androidDetails, iOS: iosDetails);

    _localNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: jsonEncode(message.data),
    );
  }

  Future<void> saveTokenToDatabase(String token) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _db.collection('users').doc(userId).set({
      'fcmToken': token,
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  void _handleMessageNavigation(Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final type = data['type'] as String?;
    if (type == null) return;

    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      final userDoc = await _db.collection('users').doc(uid).get();
      final role = userDoc.data()?['role'] as String? ?? 'client';

      if (navigatorKey.currentState == null) return;

      final isBarber = role == 'barber';
      const bookingTypes = {
        'new_booking',
        'booking_update',
        'booking_cancelled',
        'booking_cancelled_by_barber',
        'booking_reminder',
        'booking_timeup',
        'leave_review',
      };

      Widget target;
      if (isBarber) {
        if (type == 'new_review') {
          target = const BarberMyReviewsScreen();
        } else if (bookingTypes.contains(type)) {
          target = const BarberBookingsPage();
        } else {
          target = const NotificationsScreen();
        }
      } else {
        if (bookingTypes.contains(type)) {
          target = const ClientBookingsPage();
        } else {
          target = const NotificationsScreen();
        }
      }

      navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => target));
    } catch (_) {}
  }
}