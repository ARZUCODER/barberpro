import 'package:equatable/equatable.dart';

class ReviewModel extends Equatable {
  final String id;
  final String barberId;
  final String clientId;
  final String clientName;
  final String? clientPhotoUrl;
  final double rating;
  final String? comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.barberId,
    required this.clientId,
    required this.clientName,
    this.clientPhotoUrl,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, barberId, clientId, clientName, clientPhotoUrl, rating, comment, createdAt];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'barberId': barberId,
      'clientId': clientId,
      'clientName': clientName,
      'clientPhotoUrl': clientPhotoUrl,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] as String,
      barberId: map['barberId'] as String,
      clientId: map['clientId'] as String,
      clientName: map['clientName'] as String,
      clientPhotoUrl: map['clientPhotoUrl'] as String?,
      rating: (map['rating'] as num).toDouble(),
      comment: map['comment'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}