import 'package:barberpro/core/services/biometric_helper.dart';
import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:barberpro/features/security/presentation/screens/change_pin_screen.dart';
import 'package:barberpro/features/security/presentation/screens/set_pin_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PinManagementScreen extends ConsumerStatefulWidget {
  const PinManagementScreen({super.key});

  @override
  ConsumerState<PinManagementScreen> createState() =>
      _PinManagementScreenState();
}

class _PinManagementScreenState extends ConsumerState<PinManagementScreen> {
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadBiometric();
  }

  Future<void> _loadBiometric() async {
    final available = await BiometricHelper.isAvailable();
    final enabled = await ref.read(secureStorageProvider).isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _biometricEnabled = enabled;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    final storage = ref.read(secureStorageProvider);
    if (value) {
      final ok = await BiometricHelper.authenticate();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("pin_biometricFailed".tr())),
          );
        }
        return;
      }
      await storage.setBiometricEnabled(true);
    } else {
      await storage.setBiometricEnabled(false);
    }
    if (mounted) setState(() => _biometricEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    final secureStorage = ref.watch(secureStorageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text("barberProfile_edit_pin".tr()),
      ),
      body: FutureBuilder<bool>(
        future: secureStorage.hasPin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final hasPin = snapshot.data ?? false;

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (!hasPin)
                ListTile(
                  leading: const Icon(Icons.add_moderator_outlined),
                  title: Text("pin_setupTitle".tr()),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const SetPinScreen(isInitialSetup: false)),
                    );
                    await _loadBiometric();
                    setState(() {});
                  },
                )
              else ...[
                ListTile(
                  leading: const Icon(Icons.password_rounded),
                  title: Text("pin_changeTitle".tr()),
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ChangePinScreen()),
                    );
                    setState(() {});
                  },
                ),
                if (_biometricAvailable) ...[
                  const Divider(),
                  SwitchListTile(
                    secondary: Icon(Icons.fingerprint_rounded,
                        color: Theme.of(context).primaryColor),
                    title: Text("pin_biometricToggle".tr()),
                    subtitle: Text("pin_biometricToggleSub".tr()),
                    value: _biometricEnabled,
                    onChanged: _toggleBiometric,
                  ),
                ],
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.no_encryption_gmailerrorred_outlined,
                      color: Colors.red),
                  title: Text("pin_removePin".tr(),
                      style: const TextStyle(color: Colors.red)),
                  onTap: () async {
                    await secureStorage.deletePin();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("pin_pinRemovedSuccess".tr())),
                      );
                      setState(() => _biometricEnabled = false);
                    }
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}