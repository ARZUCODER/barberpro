import 'package:barberpro/data/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(FirebaseFirestore.instance, FirebaseAuth.instance);
});

class BookingRepository {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  BookingRepository(this._db, this._auth);

  Future<void> createBooking(BookingModel booking) async {
    await _db.collection('bookings').doc(booking.id).set(booking.toMap());
  }

  Future<List<BookingModel>> getBookingsForBarberOnDate(String barberId, DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    try {
      final snapshot = await _db
          .collection('bookings')
          .where('barberId', isEqualTo: barberId)
          .where('dateTime', isGreaterThanOrEqualTo: startOfDay.toIso8601String())
          .where('dateTime', isLessThanOrEqualTo: endOfDay.toIso8601String())
          .get();

      final bookings = snapshot.docs
          .map((doc) {
            try {
              return BookingModel.fromMap(doc.data());
            } catch (_) {
              return null;
            }
          })
          .whereType<BookingModel>()
          .where((b) =>
              b.status != BookingStatus.cancelled &&
              b.status != BookingStatus.cancelledByBarber)
          .toList();

      return bookings;
    } catch (e) {
      try {
        final snapshot = await _db
            .collection('bookings')
            .where('barberId', isEqualTo: barberId)
            .get();

        return snapshot.docs
            .map((doc) {
              try {
                return BookingModel.fromMap(doc.data());
              } catch (_) {
                return null;
              }
            })
            .whereType<BookingModel>()
            .where((b) {
              final bDate = b.dateTime;
              return bDate.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
                  bDate.isBefore(endOfDay.add(const Duration(seconds: 1))) &&
                  b.status != BookingStatus.cancelled &&
                  b.status != BookingStatus.cancelledByBarber;
            })
            .toList();
      } catch (_) {
        return [];
      }
    }
  }

  Stream<List<BookingModel>> getMyClientBookingsStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _db
        .collection('bookings')
        .where('clientId', isEqualTo: uid)
        .orderBy('dateTime', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) {
              try {
                return BookingModel.fromMap(doc.data());
              } catch (_) {
                return null;
              }
            })
            .whereType<BookingModel>()
            .toList());
  }

  Stream<List<BookingModel>> getMyBarberBookingsStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _db
        .collection('bookings')
        .where('barberId', isEqualTo: uid)
        .orderBy('dateTime', descending: false)
        .snapshots()
        .asyncMap((snap) async {
      final bookings = await Future.wait(snap.docs.map((doc) async {
        try {
          var booking = BookingModel.fromMap(doc.data());
          try {
            final clientDoc = await _db.collection('users').doc(booking.clientId).get();
            if (clientDoc.exists && clientDoc.data() != null) {
              final d = clientDoc.data()!;
              return booking.copyWith(
                clientName: d['name'],
                clientPhoneNumber: d['phoneNumber'],
                clientPhotoUrl: d['photoUrl'],
              );
            }
          } catch (_) {}
          return booking;
        } catch (_) {
          return null;
        }
      }));
      return bookings.whereType<BookingModel>().toList();
    });
  }

  Future<void> updateBookingStatus(
    String bookingId,
    BookingStatus status, {
    String? reason,
  }) async {
    final data = <String, dynamic>{'status': status.name};
    if (reason != null) data['cancellationReason'] = reason;
    await _db.collection('bookings').doc(bookingId).update(data);
  }

  Stream<List<BookingModel>> getTodayBarberBookingsStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();

    return _db
        .collection('bookings')
        .where('barberId', isEqualTo: uid)
        .where('dateTime', isGreaterThanOrEqualTo: startOfDay)
        .where('dateTime', isLessThanOrEqualTo: endOfDay)
        .orderBy('dateTime')
        .snapshots()
        .asyncMap((snap) async {
      final bookings = await Future.wait(snap.docs.map((doc) async {
        try {
          var booking = BookingModel.fromMap(doc.data());
          try {
            final clientDoc = await _db.collection('users').doc(booking.clientId).get();
            if (clientDoc.exists && clientDoc.data() != null) {
              final d = clientDoc.data()!;
              return booking.copyWith(
                clientName: d['name'],
                clientPhoneNumber: d['phoneNumber'],
                clientPhotoUrl: d['photoUrl'],
              );
            }
          } catch (_) {}
          return booking;
        } catch (_) {
          return null;
        }
      }));
      return bookings.whereType<BookingModel>().toList();
    });
  }
}
