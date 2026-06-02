import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/services/locale_service.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/screens/role_selection_screen.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_dashboard_screen.dart';
import 'package:barberpro/features/dashboard_client/presentation/screens/client_dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authProvider = StateNotifierProvider<AuthProvider, AuthState>((ref) {
  return AuthProvider(
    FirebaseAuth.instance,
    ref.read(firestoreServiceProvider),
    ref.read(authRepositoryProvider),
  );
});

@immutable
class AuthState {
  final bool isLoading;
  final String? errorKey;

  const AuthState({this.isLoading = false, this.errorKey});

  AuthState copyWith({bool? isLoading, String? errorKey, bool clearError = false}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorKey: clearError ? null : errorKey ?? this.errorKey,
    );
  }
}

class AuthProvider extends StateNotifier<AuthState> {
  final FirebaseAuth _auth;
  final FirestoreService _firestoreService;
  final AuthRepository _authRepository;
  AuthProvider(this._auth, this._firestoreService, this._authRepository)
      : super(const AuthState());

  /// Register a brand-new account with phone number + password.
  Future<void> registerWithPassword(
      String phone, String password, BuildContext context) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authRepository.registerWithPhonePassword(phone, password);
      await _handleAuthenticationSuccess(context);
      state = state.copyWith(isLoading: false);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(isLoading: false, errorKey: _mapAuthError(e.code));
    } catch (e) {
      state = state.copyWith(isLoading: false, errorKey: "common_error");
    }
  }

  /// Log in to an existing account with phone number + password.
  Future<void> signInWithPassword(
      String phone, String password, BuildContext context) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      await _authRepository.signInWithPhonePassword(phone, password);
      await _handleAuthenticationSuccess(context);
      state = state.copyWith(isLoading: false);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(isLoading: false, errorKey: _mapAuthError(e.code));
    } catch (e) {
      state = state.copyWith(isLoading: false, errorKey: "common_error");
    }
  }

  Future<void> _handleAuthenticationSuccess(BuildContext context) async {
    final user = _auth.currentUser;
    if (user != null) {
      final userExists = await _firestoreService.doesUserExist(user.uid);

      if (context.mounted) {
        await LocaleService.sync(context.locale);
      }

      if (context.mounted) {
        if (userExists) {
          await _navigateToDashboard(context, user.uid);
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                (route) => false,
          );
        }
      }
    }
  }

  Future<void> _navigateToDashboard(BuildContext context, String uid) async {
    final userModel = await _firestoreService.getUser(uid);
    if (context.mounted && userModel != null) {
      if (userModel.role == UserRole.client) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const ClientDashboardScreen()),
              (route) => false,
        );
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const BarberDashboardScreen()),
              (route) => false,
        );
      }
    }
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-phone-number': return 'auth_phoneInvalidError';
      case 'too-many-requests': return 'auth_tooManyRequestsError';
      case 'email-already-in-use': return 'auth_phoneAlreadyInUse';
      case 'weak-password': return 'auth_weakPassword';
      case 'wrong-password':
      case 'invalid-credential':
      case 'user-not-found': return 'auth_wrongPhoneOrPassword';
      case 'user-disabled': return 'auth_userDisabled';
      default: return 'common_error';
    }
  }
}