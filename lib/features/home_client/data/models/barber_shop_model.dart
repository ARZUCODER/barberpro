// lib/features/home_client/data/models/barber_shop_model.dart

class BarberShopModel {
  final String id;
  final String name;
  final String address;
  final double rating;
  final int reviewCount;
  final double distance;
  final String imageUrl;

  BarberShopModel({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.reviewCount,
    required this.distance,
    required this.imageUrl,
  });
}