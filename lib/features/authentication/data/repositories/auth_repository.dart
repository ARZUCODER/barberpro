// lib/features/authentication/data/repositories/auth_repository.dart

import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    FirebaseAuth.instance,
    ref.read(firestoreServiceProvider),
    ref.read(secureStorageProvider),
    FirebaseFirestore.instance,
    FirebaseFunctions.instance,
  );
});

class AuthRepository {
  final FirebaseAuth _auth;
  final FirestoreService _firestoreService;
  final SecureStorageService _secureStorage;
  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  AuthRepository(this._auth, this._firestoreService, this._secureStorage, this._db, this._functions);

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // ---------------------------------------------------------------------------
  // Phone + password authentication.
  //
  // Firebase Auth has no native "phone + password" provider, so we map a phone
  // number to a synthetic email (`998901234567@barberpro.app`) and use the
  // Email/Password provider underneath. This works on web too (no SMS needed).
  // NOTE: the Email/Password provider must be enabled in the Firebase console.
  // ---------------------------------------------------------------------------

  static const String _phoneEmailDomain = 'barberpro.app';

  String _phoneToEmail(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return '$digits@$_phoneEmailDomain';
  }

  /// Restores a human-readable phone number from the synthetic email.
  static String? phoneFromEmail(String? email) {
    if (email == null || !email.endsWith('@$_phoneEmailDomain')) return null;
    final digits = email.split('@').first;
    return '+$digits';
  }

  Future<User?> registerWithPhonePassword(String phone, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: _phoneToEmail(phone),
      password: password,
    );
    return cred.user;
  }

  Future<User?> signInWithPhonePassword(String phone, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: _phoneToEmail(phone),
      password: password,
    );
    return cred.user;
  }

  Future<User?> signInWithGoogle() async {
    try {
      // On web the redirect/popup flow is required; the google_sign_in plugin
      // flow used on mobile does not work in browsers.
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final userCredential = await _auth.signInWithPopup(provider);
        return userCredential.user;
      }

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      throw Exception("Google orqali kirishda xatolik: $e");
    }
  }

  Future<void> requestAccountDeletion() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _functions.httpsCallable('deleteAccountFully').call();
      await signOut();
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'unauthenticated') {
        throw Exception("Hisobni o'chirish uchun iltimos, dasturdan chiqib, qayta kiring.");
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  /// Picks the best available phone number for a new profile, recovering it
  /// from the synthetic email when the user signed up with phone + password.
  String _resolvePhone(User u, String? provided) {
    if (provided != null && provided.isNotEmpty) return provided;
    if (u.phoneNumber != null && u.phoneNumber!.isNotEmpty) return u.phoneNumber!;
    return phoneFromEmail(u.email) ?? u.email ?? '';
  }

  Future<void> createClient(String name, {String? phoneNumber}) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) throw Exception("Foydalanuvchi tizimga kirmagan.");

    final user = UserModel(
      uid: firebaseUser.uid, // Qoidaga mos
      phoneNumber: _resolvePhone(firebaseUser, phoneNumber),
      name: name,
      role: UserRole.client, // Qoidaga mos
      createdAt: DateTime.now(),
      photoUrl: firebaseUser.photoURL,
    );
    await _firestoreService.createUser(user);
  }

  Future<void> createBarber({
    required String name,
    required String shopName,
    required GeoPoint location,
    required String address,
    required List<ServiceModel> services,
    required Map<String, dynamic> workHours,
    String? phoneNumber,
    String? salonId,
    String? salonName,
    bool isSalonOwner = false,
  }) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) throw Exception("Foydalanuvchi tizimga kirmagan.");

    final now = DateTime.now();

    final user = UserModel(
      uid: firebaseUser.uid, // Qoidaga mos
      phoneNumber: _resolvePhone(firebaseUser, phoneNumber),
      name: name,
      role: UserRole.barber, // Qoidaga mos
      shopName: shopName,
      location: location,
      address: address,
      workHours: workHours,
      createdAt: now,
      isSubscribed: true,
      subscriptionEndDate: null,
      salonId: salonId,
      salonName: salonName,
      isSalon: isSalonOwner,
      photoUrl: firebaseUser.photoURL,
    );
    await _firestoreService.createUser(user);

    final batch = _db.batch();
    for (var service in services) {
      final serviceRef = _db
          .collection('users')
          .doc(user.uid)
          .collection('services')
          .doc(service.id);
      batch.set(serviceRef, service.toMap());
    }
    await batch.commit();
  }

  Future<void> signOut() async {
    // PIN kod saqlanib qolsin — keyingi kirishda SMS kerak bo'lmasin
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  Future<void> fullSignOut() async {
    await _secureStorage.deletePin();
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}