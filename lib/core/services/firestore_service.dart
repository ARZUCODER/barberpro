// lib/core/services/firestore_service.dart

import 'package:barberpro/data/models/portfolio_item_model.dart';
import 'package:barberpro/data/models/review_model.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(FirebaseFirestore.instance);
});

class FirestoreService {
  final FirebaseFirestore _db;
  FirestoreService(this._db);

  Future<void> createUser(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<UserModel?> getUser(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return UserModel.fromMap(snapshot.data()!);
      }
      return null;
    });
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  Future<void> updateUserLocation({required String uid, required GeoPoint location, required String address}) async {
    await _db.collection('users').doc(uid).update({'location': location, 'address': address});
  }

  Future<bool> doesUserExist(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists;
  }

  Future<List<ServiceModel>> getServices(String barberId) async {
    final snapshot = await _db.collection('users').doc(barberId).collection('services').get();
    return snapshot.docs.map((doc) => ServiceModel.fromMap(doc.data())).toList();
  }

  Future<void> addService(String barberId, ServiceModel service) async {
    await _db.collection('users').doc(barberId).collection('services').doc(service.id).set(service.toMap());
  }

  Future<void> deleteService(String barberId, String serviceId) async {
    await _db.collection('users').doc(barberId).collection('services').doc(serviceId).delete();
  }

  Future<void> updateBarberWorkHours(String barberId, Map<String, dynamic> workHours) async {
    await _db.collection('users').doc(barberId).update({'workHours': workHours});
  }

  Future<void> addPortfolioItem(String barberId, PortfolioItemModel item) async {
    await _db.collection('users').doc(barberId).collection('portfolio').doc(item.id).set(item.toMap());
  }

  Future<void> deletePortfolioItem(String barberId, String itemId) async {
    await _db.collection('users').doc(barberId).collection('portfolio').doc(itemId).delete();
  }

  Stream<List<PortfolioItemModel>> getPortfolioItemsStream(String barberId) {
    return _db.collection('users').doc(barberId).collection('portfolio').orderBy('createdAt', descending: true).snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => PortfolioItemModel.fromMap(doc.data())).toList());
  }

  Future<void> addReview(ReviewModel review) async {
    await _db.collection('users').doc(review.barberId).collection('reviews').doc(review.id).set(review.toMap());
  }

  Future<List<ReviewModel>> getReviews(String barberId) async {
    final snapshot = await _db.collection('users').doc(barberId).collection('reviews').orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => ReviewModel.fromMap(doc.data()!)).toList();
  }

  Future<void> markNotificationsAsRead(String userId) async {
    final snapshot = await _db.collection('users').doc(userId).collection('notifications').where('isRead', isEqualTo: false).get();
    final batch = _db.batch();
    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }
}