// lib/features/home_client/presentation/providers/home_provider.dart

import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/home_client/data/repositories/home_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

enum SortOption { distance, rating, date }

class BarbersState {
  final AsyncValue<List<UserModel>> barbers;
  final SortOption sortOption;
  final String searchQuery;
  final bool hasMore;
  final bool isLoadingMore;

  const BarbersState({
    this.barbers = const AsyncLoading(),
    this.sortOption = SortOption.distance,
    this.searchQuery = '',
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  BarbersState copyWith({
    AsyncValue<List<UserModel>>? barbers,
    SortOption? sortOption,
    String? searchQuery,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return BarbersState(
      barbers: barbers ?? this.barbers,
      sortOption: sortOption ?? this.sortOption,
      searchQuery: searchQuery ?? this.searchQuery,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

final barbersProvider =
    StateNotifierProvider.autoDispose<BarbersNotifier, BarbersState>((ref) {
  return BarbersNotifier(ref);
});

class BarbersNotifier extends StateNotifier<BarbersState> {
  final Ref _ref;
  List<UserModel> _allLoadedBarbers = [];
  DocumentSnapshot? _lastDoc;

  BarbersNotifier(this._ref) : super(const BarbersState()) {
    _fetchFirstPage();
  }

  Future<void> _fetchFirstPage() async {
    state = state.copyWith(barbers: const AsyncLoading());
    _allLoadedBarbers = [];
    _lastDoc = null;

    try {
      final result = await _ref.read(homeRepositoryProvider).getBarbersPaged();
      _allLoadedBarbers = result.barbers;
      _lastDoc = result.lastDoc;

      final userLocation = await _ref.read(userLocationProvider.future);
      final defaultSort =
          userLocation != null ? SortOption.distance : SortOption.rating;

      state = state.copyWith(
        sortOption: defaultSort,
        hasMore: result.hasMore,
      );
      _applyFiltersAndSort();
    } catch (e, stack) {
      state = state.copyWith(barbers: AsyncError(e, stack));
    }
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.isLoadingMore || _lastDoc == null) return;

    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await _ref
          .read(homeRepositoryProvider)
          .getBarbersPaged(startAfter: _lastDoc);
      _allLoadedBarbers = [..._allLoadedBarbers, ...result.barbers];
      _lastDoc = result.lastDoc;
      state = state.copyWith(
        hasMore: result.hasMore,
        isLoadingMore: false,
      );
      _applyFiltersAndSort();
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<void> refresh() async {
    await _fetchFirstPage();
  }

  void setSortOption(SortOption option) {
    if (state.sortOption == option) return;
    state = state.copyWith(sortOption: option);
    _applyFiltersAndSort();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query.toLowerCase());
    _applyFiltersAndSort();
  }

  void _applyFiltersAndSort() {
    List<UserModel> list = List.from(_allLoadedBarbers);

    if (state.searchQuery.isNotEmpty) {
      list = list.where((b) {
        final nameMatch =
            b.name?.toLowerCase().contains(state.searchQuery) ?? false;
        final shopMatch =
            b.shopName?.toLowerCase().contains(state.searchQuery) ?? false;
        return nameMatch || shopMatch;
      }).toList();
    }

    final userLocation = _ref.read(userLocationProvider).value;
    switch (state.sortOption) {
      case SortOption.distance:
        if (userLocation != null) {
          list.sort((a, b) {
            if (a.location == null) return 1;
            if (b.location == null) return -1;
            final dA = Geolocator.distanceBetween(
                userLocation.latitude, userLocation.longitude,
                a.location!.latitude, a.location!.longitude);
            final dB = Geolocator.distanceBetween(
                userLocation.latitude, userLocation.longitude,
                b.location!.latitude, b.location!.longitude);
            return dA.compareTo(dB);
          });
        } else {
          list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        }
        break;
      case SortOption.rating:
        list.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
      case SortOption.date:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    state = state.copyWith(barbers: AsyncData(list));
  }
}

final userLocationProvider = FutureProvider.autoDispose<Position?>((ref) async {
  try {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  } catch (_) {
    return null;
  }
});
