import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/data/models/notification_model.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_bookings_page.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_my_reviews_screen.dart';
import 'package:barberpro/features/bookings_client/presentation/screens/client_bookings_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

final notificationsStreamProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('notifications')
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((snap) => snap.docs
          .map((doc) => NotificationModel.fromMap(doc.id, doc.data()))
          .toList());
});

final unreadNotificationsCountProvider = StreamProvider.autoDispose<int>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId == null) return Stream.value(0);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('notifications')
      .where('isRead', isEqualTo: false)
      .snapshots()
      .map((snap) => snap.size);
});

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _markAsRead();
  }

  Future<void> _markAsRead() async {
    await Future.delayed(const Duration(seconds: 2));
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null && mounted) {
      ref.read(firestoreServiceProvider).markNotificationsAsRead(userId);
    }
  }

  void _handleNotificationTap(BuildContext context, WidgetRef ref, NotificationModel n) {
    final type = n.data?['type'] as String?;
    if (type == null) return;

    final role = ref.read(userStreamProvider).value?.role ?? UserRole.client;
    final isBarber = role == UserRole.barber;
    const bookingTypes = {
      'new_booking',
      'booking_update',
      'booking_cancelled',
      'booking_cancelled_by_barber',
    };

    if (isBarber) {
      if (type == 'new_review') {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BarberMyReviewsScreen()),
        );
      } else if (bookingTypes.contains(type)) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const BarberBookingsPage()),
        );
      }
    } else {
      if (bookingTypes.contains(type)) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ClientBookingsPage()),
        );
      }
    }
  }

  IconData _iconFor(Map<String, dynamic>? data) {
    switch (data?['type']) {
      case 'new_booking': return Icons.calendar_month_rounded;
      case 'booking_update': return Icons.sync_alt_rounded;
      case 'new_review': return Icons.star_rounded;
      case 'booking_cancelled':
      case 'booking_cancelled_by_barber': return Icons.cancel_rounded;
      case 'broadcast': return Icons.campaign_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _colorFor(Map<String, dynamic>? data, Color primary) {
    switch (data?['type']) {
      case 'booking_cancelled':
      case 'booking_cancelled_by_barber': return AppColors.error;
      case 'new_review': return AppColors.warning;
      default: return primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final notificationsAsync = ref.watch(notificationsStreamProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: Text(
          "notifications_title".tr(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: primary,
        onRefresh: () async {
          ref.invalidate(notificationsStreamProvider);
          await ref.read(notificationsStreamProvider.future);
        },
        child: notificationsAsync.when(
          data: (notifications) {
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkCard : AppColors.lightCard,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          width: 0.5,
                        ),
                      ),
                      child: Icon(
                        Icons.notifications_off_outlined,
                        size: 36,
                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "notifications_empty".tr(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "notifications_emptySubtitle".tr(),
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final n = notifications[index];
                final color = _colorFor(n.data, primary);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: n.isRead
                        ? (isDark ? AppColors.darkCard : AppColors.lightCard)
                        : color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: n.isRead
                          ? (isDark ? AppColors.darkBorder : AppColors.lightBorder)
                          : color.withOpacity(0.25),
                      width: n.isRead ? 0.5 : 1,
                    ),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _handleNotificationTap(context, ref, n),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(_iconFor(n.data), color: color, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          n.localizedTitle((k, a) => k.tr(namedArgs: a)),
                                          style: TextStyle(
                                            fontWeight: n.isRead
                                                ? FontWeight.w500
                                                : FontWeight.w700,
                                            fontSize: 14,
                                            color: isDark ? AppColors.darkText : AppColors.lightText,
                                          ),
                                        ),
                                      ),
                                      if (!n.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(
                                            color: color,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    n.localizedBody((k, a) => k.tr(namedArgs: a)),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    timeago.format(
                                      n.createdAt,
                                      locale: context.locale.languageCode,
                                    ),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, s) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded,
                    size: 48, color: AppColors.error),
                const SizedBox(height: 12),
                Text("common_error".tr(),
                    style: const TextStyle(color: AppColors.error)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
