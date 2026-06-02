// lib/data/models/booking_model.dart

import 'package:barberpro/data/models/service_model.dart';
import 'package:equatable/equatable.dart';

enum BookingStatus { pending, confirmed, completed, cancelled, cancelledByBarber }

class BookingModel extends Equatable {
  final String id;
  final String barberId;
  final String clientId;
  final DateTime dateTime;
  final List<ServiceModel> services;
  final int totalPrice;
  final int totalDuration;
  final BookingStatus status;
  final DateTime createdAt;
  final String? barberName;
  final String? barberShopName;
  final String? clientName;
  final String? clientPhoneNumber;
  final String? clientPhotoUrl; // YANGI MAYDON
  final String? cancellationReason;
  final int coinsUsed;

  const BookingModel({
    required this.id,
    required this.barberId,
    required this.clientId,
    required this.dateTime,
    required this.services,
    required this.totalPrice,
    required this.totalDuration,
    required this.status,
    required this.createdAt,
    this.barberName,
    this.barberShopName,
    this.clientName,
    this.clientPhoneNumber,
    this.clientPhotoUrl, // YANGI MAYDON
    this.cancellationReason,
    this.coinsUsed = 0,
  });

  @override
  List<Object?> get props => [
    id, barberId, clientId, dateTime, services, totalPrice, totalDuration,
    status, createdAt, barberName, barberShopName, clientName,
    clientPhoneNumber, clientPhotoUrl, cancellationReason, coinsUsed
  ];

  BookingModel copyWith({
    String? clientName,
    String? clientPhoneNumber,
    String? clientPhotoUrl,
  }) {
    return BookingModel(
      id: id, barberId: barberId, clientId: clientId, dateTime: dateTime,
      services: services, totalPrice: totalPrice, totalDuration: totalDuration,
      status: status, createdAt: createdAt, barberName: barberName,
      barberShopName: barberShopName,
      clientName: clientName ?? this.clientName,
      clientPhoneNumber: clientPhoneNumber ?? this.clientPhoneNumber,
      clientPhotoUrl: clientPhotoUrl ?? this.clientPhotoUrl,
      cancellationReason: cancellationReason, coinsUsed: coinsUsed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barberId': barberId,
      'clientId': clientId,
      'dateTime': dateTime.toIso8601String(),
      'services': services.map((s) => s.toMap()).toList(),
      'totalPrice': totalPrice,
      'totalDuration': totalDuration,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'barberName': barberName,
      'barberShopName': barberShopName,
      'clientName': clientName,
      'clientPhoneNumber': clientPhoneNumber,
      'clientPhotoUrl': clientPhotoUrl,
      'cancellationReason': cancellationReason,
      'coinsUsed': coinsUsed,
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] as String,
      barberId: map['barberId'] as String,
      clientId: map['clientId'] as String,
      dateTime: DateTime.parse(map['dateTime'] as String),
      services: (map['services'] as List<dynamic>).map((s) => ServiceModel.fromMap(s)).toList(),
      totalPrice: map['totalPrice'] as int,
      totalDuration: map['totalDuration'] as int,
      status: BookingStatus.values.firstWhere((e) => e.name == map['status'], orElse: () => BookingStatus.pending),
      createdAt: DateTime.parse(map['createdAt'] as String),
      barberName: map['barberName'],
      barberShopName: map['barberShopName'],
      clientName: map['clientName'],
      clientPhoneNumber: map['clientPhoneNumber'],
      clientPhotoUrl: map['clientPhotoUrl'],
      cancellationReason: map['cancellationReason'],
      coinsUsed: map['coinsUsed'] as int? ?? 0,
    );
  }
}