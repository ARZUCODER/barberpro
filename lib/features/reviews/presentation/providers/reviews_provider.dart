// lib/features/reviews/presentation/providers/reviews_provider.dart

import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/data/models/review_model.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/home_client/presentation/providers/home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final reviewsProvider = FutureProvider.autoDispose
    .family<List<ReviewModel>, String>((ref, barberId) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getReviews(barberId);
});

final reviewSubmitProvider =
StateNotifierProvider.autoDispose<ReviewSubmitNotifier, AsyncValue<void>>(
        (ref) {
      return ReviewSubmitNotifier(ref);
    });

class ReviewSubmitNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  ReviewSubmitNotifier(this._ref) : super(const AsyncData(null));

  Future<void> submitReview({
    required String barberId,
    required double rating,
    required String? comment,
  }) async {
    state = const AsyncLoading();
    try {
      final currentUser = _ref.read(authRepositoryProvider).getCurrentUser();
      if (currentUser == null) {
        throw Exception("Mijoz topilmadi");
      }

      final clientProfile = _ref.read(clientUserProvider).value;
      if (clientProfile == null) {
        throw Exception("Mijoz profili topilmadi");
      }

      final newReview = ReviewModel(
        id: const Uuid().v4(),
        barberId: barberId,
        clientId: currentUser.uid,
        clientName: clientProfile.name ?? "Noma'lum",
        clientPhotoUrl: clientProfile.photoUrl,
        rating: rating,
        comment: comment,
        createdAt: DateTime.now(),
      );

      await _ref.read(firestoreServiceProvider).addReview(newReview);

      _ref.invalidate(reviewsProvider(barberId));
      _ref.invalidate(barbersProvider);

      state = const AsyncData(null);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}