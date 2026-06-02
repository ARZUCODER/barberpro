import 'package:cloud_firestore/cloud_firestore.dart';

class PromoCodeModel {
  final String id;
  final String code;
  final String description;
  final bool isActive;
  final bool isUnlimited;
  final int maxUsage;
  final int usageCount;
  final DateTime createdAt;
  final DateTime? expiresAt;

  const PromoCodeModel({
    required this.id,
    required this.code,
    required this.description,
    required this.isActive,
    required this.isUnlimited,
    required this.maxUsage,
    required this.usageCount,
    required this.createdAt,
    this.expiresAt,
  });

  bool get isExpired => expiresAt != null && DateTime.now().isAfter(expiresAt!);
  bool get isUsable => isActive && !isExpired && (isUnlimited || usageCount < maxUsage);

  factory PromoCodeModel.fromMap(String id, Map<String, dynamic> map) {
    return PromoCodeModel(
      id: id,
      code: map['code'] as String,
      description: map['description'] as String? ?? '',
      isActive: map['isActive'] as bool? ?? true,
      isUnlimited: map['isUnlimited'] as bool? ?? true,
      maxUsage: map['maxUsage'] as int? ?? -1,
      usageCount: map['usageCount'] as int? ?? 0,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      expiresAt: map['expiresAt'] is Timestamp
          ? (map['expiresAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'description': description,
      'isActive': isActive,
      'isUnlimited': isUnlimited,
      'maxUsage': maxUsage,
      'usageCount': usageCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
    };
  }
}
