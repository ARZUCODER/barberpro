import 'package:equatable/equatable.dart';

class PortfolioItemModel extends Equatable {
  final String id;
  final String imageUrl;
  final DateTime createdAt;

  const PortfolioItemModel({
    required this.id,
    required this.imageUrl,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, imageUrl, createdAt];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory PortfolioItemModel.fromMap(Map<String, dynamic> map) {
    return PortfolioItemModel(
      id: map['id'] as String,
      imageUrl: map['imageUrl'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}