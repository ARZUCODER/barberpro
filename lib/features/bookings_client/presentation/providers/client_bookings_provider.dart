// lib/features/bookings_client/presentation/providers/client_bookings_provider.dart

import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final clientBookingsProvider =
StreamProvider.autoDispose<List<BookingModel>>((ref) {
  final bookingRepository = ref.watch(bookingRepositoryProvider);
  return bookingRepository.getMyClientBookingsStream();
});