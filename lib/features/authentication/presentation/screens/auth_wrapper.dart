// lib/features/authentication/presentation/screens/auth_wrapper.dart

import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/authentication/presentation/screens/phone_auth_screen.dart';
import 'package:barberpro/features/security/presentation/screens/security_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const PhoneAuthScreen();
        } else {
          return _UserDataChecker(uid: user.uid);
        }
      },
      loading: () =>
      const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) =>
          Scaffold(body: Center(child: Text('Xatolik: $err'))),
    );
  }
}

class _UserDataChecker extends ConsumerStatefulWidget {
  final String uid;
  const _UserDataChecker({required this.uid});

  @override
  ConsumerState<_UserDataChecker> createState() => _UserDataCheckerState();
}

class _UserDataCheckerState extends ConsumerState<_UserDataChecker> {
  @override
  Widget build(BuildContext context) {
    final userFuture = ref.watch(firestoreServiceProvider).getUser(widget.uid);

    return FutureBuilder<UserModel?>(
      future: userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return const PhoneAuthScreen();
        }
        if (snapshot.hasData && snapshot.data != null) {
          final userModel = snapshot.data!;
          return SecurityWrapper(user: userModel);
        } else {
          return const PhoneAuthScreen();
        }
      },
    );
  }
}