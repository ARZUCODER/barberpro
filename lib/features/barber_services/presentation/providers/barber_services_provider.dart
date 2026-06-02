import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final barberServicesProvider = StateNotifierProvider.autoDispose<
    BarberServicesNotifier, AsyncValue<List<ServiceModel>>>((ref) {
  return BarberServicesNotifier(ref);
});

class BarberServicesNotifier
    extends StateNotifier<AsyncValue<List<ServiceModel>>> {
  final Ref _ref;
  final String? _barberId;

  BarberServicesNotifier(this._ref)
      : _barberId = _ref.read(authRepositoryProvider).getCurrentUser()?.uid,
        super(const AsyncLoading()) {
    _fetchServices();
  }

  Future<void> _fetchServices() async {
    if (_barberId == null) {
      state = AsyncError("Foydalanuvchi topilmadi", StackTrace.current);
      return;
    }
    try {
      final services =
      await _ref.read(firestoreServiceProvider).getServices(_barberId!);
      state = AsyncData(services);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> addService(String name, int price, int duration) async {
    if (_barberId == null) return;
    final newService = ServiceModel(
      id: const Uuid().v4(),
      name: name,
      price: price,
      durationInMinutes: duration,
    );

    final previousState = state;
    state.whenData((services) => state = AsyncData([...services, newService]));

    try {
      await _ref
          .read(firestoreServiceProvider)
          .addService(_barberId!, newService);
    } catch (e) {
      state = previousState;
    }
  }

  Future<void> deleteService(String serviceId) async {
    if (_barberId == null) return;

    final previousState = state;
    state.whenData((services) {
      state = AsyncData(services.where((s) => s.id != serviceId).toList());
    });

    try {
      await _ref
          .read(firestoreServiceProvider)
          .deleteService(_barberId!, serviceId);
    } catch (e) {
      state = previousState;
    }
  }
}