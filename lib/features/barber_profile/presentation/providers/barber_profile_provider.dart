import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/home_client/data/repositories/home_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Sartarosh xizmatlarini olib keluvchi provider
final barberServicesProvider =
FutureProvider.autoDispose.family<List<ServiceModel>, String>((ref, barberId) {
  final homeRepository = ref.watch(homeRepositoryProvider);
  return homeRepository.getBarberServices(barberId);
});

// XATOLIK SABABI: Bu provider yetishmayotgan edi
// Tanlangan xizmatlarni saqlash uchun
final selectedServicesProvider =
StateProvider.autoDispose<List<ServiceModel>>((ref) => []);

// Salon ichidagi sartaroshlarni olish
final barbersInSalonProvider =
FutureProvider.family.autoDispose<List<UserModel>, String>((ref, salonId) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .where('salonId', isEqualTo: salonId)
      .get();
  if (snapshot.docs.isEmpty) return [];
  return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
});