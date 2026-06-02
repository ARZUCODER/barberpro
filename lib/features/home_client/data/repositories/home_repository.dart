// lib/features/home_client/data/repositories/home_repository.dart

import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository(FirebaseFirestore.instance);
});

const int kBarbersPageSize = 25;

class HomeRepository {
  final FirebaseFirestore _db;
  HomeRepository(this._db);

  Future<({List<UserModel> barbers, DocumentSnapshot? lastDoc, bool hasMore})>
      getBarbersPaged({DocumentSnapshot? startAfter}) async {
    Query query = _db
        .collection('users')
        .where('role', isEqualTo: UserRole.barber.name)
        .limit(kBarbersPageSize + 1);

    if (startAfter != null) query = query.startAfterDocument(startAfter);

    final snapshot = await query.get();
    final hasMore = snapshot.docs.length > kBarbersPageSize;
    final docs = hasMore ? snapshot.docs.take(kBarbersPageSize).toList() : snapshot.docs;

    return (
      barbers: docs.map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>)).toList(),
      lastDoc: docs.isNotEmpty ? docs.last : null,
      hasMore: hasMore,
    );
  }

  Future<List<ServiceModel>> getBarberServices(String barberId) async {
    final snapshot = await _db
        .collection('users')
        .doc(barberId)
        .collection('services')
        .get();
    return snapshot.docs.map((doc) => ServiceModel.fromMap(doc.data())).toList();
  }
}
