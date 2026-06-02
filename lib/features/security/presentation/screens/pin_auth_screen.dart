// lib/features/security/presentation/screens/pin_auth_screen.dart

import 'package:barberpro/core/services/biometric_helper.dart';
import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';

class PinAuthScreen extends ConsumerStatefulWidget {
  final VoidCallback onAuthenticated;
  const PinAuthScreen({super.key, required this.onAuthenticated});

  @override
  ConsumerState<PinAuthScreen> createState() => _PinAuthScreenState();
}

class _PinAuthScreenState extends ConsumerState<PinAuthScreen> {
  final _pinController = TextEditingController();
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _initBiometric();
  }

  Future<void> _initBiometric() async {
    final enabled = await ref.read(secureStorageProvider).isBiometricEnabled();
    if (!mounted) return;
    setState(() => _biometricEnabled = enabled);
    if (enabled) _tryBiometricAuth();
  }

  Future<void> _tryBiometricAuth() async {
    final ok = await BiometricHelper.authenticate();
    if (ok && mounted) {
      widget.onAuthenticated();
    }
  }

  Future<void> _onPinCompleted(String pin) async {
    final secureStorage = ref.read(secureStorageProvider);
    final isCorrect = await secureStorage.verifyPin(pin);
    if (mounted) {
      if (isCorrect) {
        widget.onAuthenticated();
      } else {
        _pinController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("pin_incorrectPin".tr()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 60,
      textStyle: TextStyle(
        fontSize: 22,
        color:
        theme.brightness == Brightness.dark ? Colors.white : Colors.black,
      ),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.transparent),
      ),
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.lock_outline, size: 60, color: theme.primaryColor),
              const SizedBox(height: 24),
              Text(
                "pin_enterToContinue".tr(),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Pinput(
                length: 4,
                controller: _pinController,
                autofocus: true,
                obscureText: true,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: defaultPinTheme.copyWith(
                  decoration: defaultPinTheme.decoration!.copyWith(
                    border: Border.all(color: theme.primaryColor),
                  ),
                ),
                onCompleted: _onPinCompleted,
              ),
              const SizedBox(height: 28),
              if (_biometricEnabled)
                Center(
                  child: TextButton.icon(
                    onPressed: _tryBiometricAuth,
                    icon: Icon(Icons.fingerprint_rounded, color: theme.primaryColor),
                    label: Text(
                      "pin_biometricUseButton".tr(),
                      style: TextStyle(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}