import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum UserRole { client, barber, admin }

class UserModel extends Equatable {
  final String uid;
  final String? name;
  final String phoneNumber;
  final UserRole role;
  final String? photoUrl;
  final DateTime createdAt;
  final String? shopName;
  final String? address;
  final GeoPoint? location;
  final Map<String, dynamic>? workHours;
  final DateTime? subscriptionEndDate;
  final bool isSubscribed;
  final String? fcmToken;
  final double averageRating;
  final int reviewCount;
  final int bonusCoins;
  final int balance;
  final String? selectedBadge;
  final String? profileBackgroundUrl;
  final String? salonId;
  final String? salonName;
  final bool isSalon;
  final DateTime? lastAiUse;
  final bool promoUnlocked;

  const UserModel({
    required this.uid,
    this.name,
    required this.phoneNumber,
    required this.role,
    this.photoUrl,
    required this.createdAt,
    this.shopName,
    this.address,
    this.location,
    this.workHours,
    this.subscriptionEndDate,
    this.isSubscribed = false,
    this.fcmToken,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.bonusCoins = 0,
    this.balance = 0,
    this.selectedBadge,
    this.profileBackgroundUrl,
    this.salonId,
    this.salonName,
    this.isSalon = false,
    this.lastAiUse,
    this.promoUnlocked = false,
  });

  @override
  List<Object?> get props => [
    uid, name, phoneNumber, role, photoUrl, createdAt, shopName, address,
    location, workHours, subscriptionEndDate, isSubscribed, fcmToken,
    averageRating, reviewCount, bonusCoins, balance, selectedBadge,
    profileBackgroundUrl, salonId, salonName, isSalon, lastAiUse, promoUnlocked,
  ];

  UserModel copyWith({
    String? name, String? shopName, String? address, String? photoUrl,
    int? bonusCoins, int? balance, DateTime? lastAiUse, bool? promoUnlocked,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phoneNumber: phoneNumber,
      role: role,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      location: location,
      workHours: workHours,
      subscriptionEndDate: subscriptionEndDate,
      isSubscribed: isSubscribed,
      fcmToken: fcmToken,
      averageRating: averageRating,
      reviewCount: reviewCount,
      bonusCoins: bonusCoins ?? this.bonusCoins,
      balance: balance ?? this.balance,
      selectedBadge: selectedBadge,
      profileBackgroundUrl: profileBackgroundUrl,
      salonId: salonId,
      salonName: salonName,
      isSalon: isSalon,
      lastAiUse: lastAiUse ?? this.lastAiUse,
      promoUnlocked: promoUnlocked ?? this.promoUnlocked,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String?,
      phoneNumber: map['phoneNumber'] as String? ?? '',
      role: UserRole.values.firstWhere((e) => e.name == map['role'], orElse: () => UserRole.client),
      photoUrl: map['photoUrl'] as String?,
      createdAt: (map['createdAt'] is Timestamp) ? (map['createdAt'] as Timestamp).toDate() : DateTime.parse(map['createdAt'] as String),
      shopName: map['shopName'] as String?,
      address: map['address'] as String?,
      location: map['location'] as GeoPoint?,
      workHours: map['workHours'] as Map<String, dynamic>?,
      subscriptionEndDate: map['subscriptionEndDate'] == null ? null : DateTime.parse(map['subscriptionEndDate'] as String),
      isSubscribed: map['isSubscribed'] as bool? ?? false,
      fcmToken: map['fcmToken'] as String?,
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: map['reviewCount'] as int? ?? 0,
      bonusCoins: map['bonusCoins'] as int? ?? 0,
      balance: map['balance'] as int? ?? 0,
      selectedBadge: map['selectedBadge'] as String?,
      profileBackgroundUrl: map['profileBackgroundUrl'] as String?,
      salonId: map['salonId'] as String?,
      salonName: map['salonName'] as String?,
      isSalon: map['isSalon'] as bool? ?? false,
      lastAiUse: map['lastAiUse'] is Timestamp ? (map['lastAiUse'] as Timestamp).toDate() : null,
      promoUnlocked: map['promoUnlocked'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phoneNumber': phoneNumber,
      'role': role.name,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
      'shopName': shopName,
      'address': address,
      'location': location,
      'workHours': workHours,
      'subscriptionEndDate': subscriptionEndDate?.toIso8601String(),
      'isSubscribed': isSubscribed,
      'fcmToken': fcmToken,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'bonusCoins': bonusCoins,
      'balance': balance,
      'selectedBadge': selectedBadge,
      'profileBackgroundUrl': profileBackgroundUrl,
      'salonId': salonId,
      'salonName': salonName,
      'isSalon': isSalon,
      'lastAiUse': lastAiUse != null ? Timestamp.fromDate(lastAiUse!) : null,
      'promoUnlocked': promoUnlocked,
    };
  }
}