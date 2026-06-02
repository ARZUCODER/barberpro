// lib/features/booking/presentation/providers/booking_provider.dart

import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final bookingProvider = StateNotifierProvider.autoDispose<BookingNotifier, AsyncValue<void>>((ref) {
  return BookingNotifier(ref);
});

class BookingNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  BookingNotifier(this._ref) : super(const AsyncData(null));

  Future<void> createBooking({
    required String barberId,
    required String barberName,
    required String barberShopName,
    required String clientName,
    required DateTime selectedDay,
    required String selectedTime,
    required List<ServiceModel> selectedServices,
    required int totalPrice,
    required int totalDuration,
    required int coinsUsed,
  }) async {
    state = const AsyncLoading();
    try {
      final clientId = FirebaseAuth.instance.currentUser?.uid;
      if (clientId == null) throw Exception("User not logged in");

      final timeParts = selectedTime.split(':');
      final bookingDateTime = DateTime(
        selectedDay.year, selectedDay.month, selectedDay.day,
        int.parse(timeParts[0]), int.parse(timeParts[1]),
      );

      final newBooking = BookingModel(
        id: const Uuid().v4(),
        barberId: barberId,
        clientId: clientId,
        dateTime: bookingDateTime,
        services: selectedServices,
        totalPrice: totalPrice,
        totalDuration: totalDuration,
        status: BookingStatus.pending,
        createdAt: DateTime.now(),
        barberName: barberName,
        barberShopName: barberShopName,
        clientName: clientName,
        coinsUsed: coinsUsed,
      );

      await _ref.read(bookingRepositoryProvider).createBooking(newBooking);
      // Bonus coins logic is now handled by backend.

      state = const AsyncData(null);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}