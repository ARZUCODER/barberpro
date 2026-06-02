// lib/features/barber_portfolio/presentation/providers/portfolio_provider.dart

import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/services/storage_service.dart';
import 'package:barberpro/data/models/portfolio_item_model.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final portfolioProvider = StateNotifierProvider.autoDispose<PortfolioNotifier,
    AsyncValue<List<PortfolioItemModel>>>((ref) {
  return PortfolioNotifier(ref);
});

class PortfolioNotifier
    extends StateNotifier<AsyncValue<List<PortfolioItemModel>>> {
  final Ref _ref;
  final String? _barberId;

  PortfolioNotifier(this._ref)
      : _barberId = _ref.read(authRepositoryProvider).getCurrentUser()?.uid,
        super(const AsyncLoading()) {
    _fetchItems();
  }

  Future<void> _fetchItems() async {
    if (_barberId == null) {
      state = AsyncError("Foydalanuvchi topilmadi", StackTrace.current);
      return;
    }
    try {
      final items =
      await _ref.read(firestoreServiceProvider).getPortfolioItemsStream(_barberId!).first;
      state = AsyncData(items);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> addImage() async {
    if (_barberId == null) return;

    final imageFile = await _ref.read(storageServiceProvider).pickImage();
    if (imageFile == null) return;

    final tempId = const Uuid().v4();
    final tempItem = PortfolioItemModel(
        id: tempId, imageUrl: imageFile.path, createdAt: DateTime.now());
    state.whenData((items) => state = AsyncData([...items, tempItem]));

    try {
      final imageUrl = await _ref
          .read(storageServiceProvider)
          .uploadPortfolioImage(_barberId!, imageFile);

      final newItem = PortfolioItemModel(
        id: tempId,
        imageUrl: imageUrl,
        createdAt: DateTime.now(),
      );

      await _ref
          .read(firestoreServiceProvider)
          .addPortfolioItem(_barberId!, newItem);
      await _fetchItems();
    } catch (e) {
      await _fetchItems();
    }
  }

  Future<void> deleteItem(PortfolioItemModel item) async {
    if (_barberId == null) return;

    final previousState = state;
    state.whenData((items) {
      state = AsyncData(items.where((i) => i.id != item.id).toList());
    });

    try {
      await _ref.read(storageServiceProvider).deleteImage(item.imageUrl);
      await _ref
          .read(firestoreServiceProvider)
          .deletePortfolioItem(_barberId!, item.id);
    } catch (e) {
      state = previousState;
    }
  }
}