// lib/data/models/notification_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final String? titleKey;
  final String? bodyKey;
  final Map<String, String> args;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    this.titleKey,
    this.bodyKey,
    this.args = const {},
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  @override
  List<Object?> get props =>
      [id, title, body, titleKey, bodyKey, args, createdAt, isRead, data];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'titleKey': titleKey,
      'bodyKey': bodyKey,
      'args': args,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'data': data,
    };
  }

  factory NotificationModel.fromMap(String id, Map<String, dynamic> map) {
    return NotificationModel(
      id: id,
      title: map['title'] as String? ?? 'Bildirishnoma',
      body: map['body'] as String? ?? 'Yangi xabar',
      titleKey: map['titleKey'] as String?,
      bodyKey: map['bodyKey'] as String?,
      args: (map['args'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v.toString())) ??
          const {},
      createdAt: (map['createdAt'] as Timestamp? ?? Timestamp.now()).toDate(),
      isRead: map['isRead'] as bool? ?? false,
      data: map['data'] as Map<String, dynamic>?,
    );
  }

  String localizedTitle(String Function(String, Map<String, String>?) tr) =>
      titleKey != null ? tr(titleKey!, args) : title;

  String localizedBody(String Function(String, Map<String, String>?) tr) =>
      bodyKey != null ? tr(bodyKey!, args) : body;
}