// lib/features/security/presentation/screens/security_wrapper.dart

import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_dashboard_screen.dart';
import 'package:barberpro/features/dashboard_client/presentation/screens/client_dashboard_screen.dart';
import 'package:barberpro/features/security/presentation/screens/pin_auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SecurityWrapper extends ConsumerStatefulWidget {
  final UserModel user;
  const SecurityWrapper({super.key, required this.user});

  @override
  ConsumerState<SecurityWrapper> createState() => _SecurityWrapperState();
}

class _SecurityWrapperState extends ConsumerState<SecurityWrapper> {
  bool _isAuthenticated = false;

  Widget _buildDashboard() {
    if (widget.user.role == UserRole.barber) {
      return const BarberDashboardScreen();
    }
    return const ClientDashboardScreen();
  }

  @override
  Widget build(BuildContext context) {
    final secureStorage = ref.watch(secureStorageProvider);

    return FutureBuilder<bool>(
      future: secureStorage.hasPin(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final hasPin = snapshot.data ?? false;

        if (!hasPin || _isAuthenticated) {
          return _buildDashboard();
        } else {
          return PinAuthScreen(
            onAuthenticated: () {
              if (mounted) {
                setState(() {
                  _isAuthenticated = true;
                });
              }
            },
          );
        }
      },
    );
  }
}