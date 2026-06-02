// lib/features/home_client/data/services/dummy_service.dart

import 'package:barberpro/features/home_client/data/models/barber_shop_model.dart';

class DummyService {
  static List<BarberShopModel> getFeaturedBarbers() {
    return [
      BarberShopModel(
        id: '1',
        name: 'ARZU Barber',
        address: 'Oltinkoʻl tumani, Markaziy koʻcha, 15-uy',
        rating: 4.9,
        reviewCount: 85,
        distance: 1.2,
        imageUrl:
        'https://lh3.googleusercontent.com/p/AF1QipM-9yT1C203gXp1jQ6l_j_X5_7G_g0kRjKzBw8=s1360-w1360-h1020',
      ),
      BarberShopModel(
        id: '2',
        name: 'Prestige Barbershop',
        address: 'Toshkent sh., Yunusobod tumani',
        rating: 4.8,
        reviewCount: 120,
        distance: 2.5,
        imageUrl:
        'https://lh3.googleusercontent.com/p/AF1QipP0d2n5_x0o_X2n_j_Z_X_7G_g0kRjKzBw8=s1360-w1360-h1020',
      ),
      BarberShopModel(
        id: '3',
        name: 'OldBoy Barbershop',
        address: 'Toshkent sh., Mirobod tumani',
        rating: 4.7,
        reviewCount: 95,
        distance: 3.1,
        imageUrl:
        'https://lh3.googleusercontent.com/p/AF1QipN-9yT1C203gXp1jQ6l_j_X5_7G_g0kRjKzBw8=s1360-w1360-h1020',
      ),
    ];
  }
}