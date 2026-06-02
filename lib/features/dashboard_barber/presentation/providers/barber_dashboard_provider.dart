import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final barberBookingsProvider =
StreamProvider.autoDispose<List<BookingModel>>((ref) {
  final bookingRepository = ref.watch(bookingRepositoryProvider);
  return bookingRepository.getMyBarberBookingsStream();
});

final bookingActionProvider =
StateNotifierProvider.autoDispose<BookingActionNotifier, AsyncValue<void>>(
        (ref) {
      return BookingActionNotifier(ref);
    });

class BookingActionNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  BookingActionNotifier(this._ref) : super(const AsyncData(null));

  Future<void> updateStatus(String bookingId, BookingStatus status,
      {String? reason}) async {
    state = const AsyncLoading();
    try {
      await _ref
          .read(bookingRepositoryProvider)
          .updateBookingStatus(bookingId, status, reason: reason);



      state = const AsyncData(null);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}