// lib/core/providers/user_data_provider.dart

import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userStreamProvider = StreamProvider.autoDispose<UserModel?>((ref) {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId != null) {
    return ref.watch(firestoreServiceProvider).getUserStream(userId);
  }
  return Stream.value(null);
});

final barberUserProvider = Provider.autoDispose<AsyncValue<UserModel?>>((ref) {
  return ref.watch(userStreamProvider);
});

final clientUserProvider = Provider.autoDispose<AsyncValue<UserModel?>>((ref) {
  return ref.watch(userStreamProvider);
});