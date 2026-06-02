import 'package:barberpro/core/services/biometric_helper.dart';
import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';
enum SetPinStep { enter, confirm }
class SetPinScreen extends ConsumerStatefulWidget {
  final bool isInitialSetup;
  const SetPinScreen({super.key, this.isInitialSetup = false});
  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}
class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  final _pinController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  SetPinStep _currentStep = SetPinStep.enter;
  String _firstPin = '';
  void _onPinCompleted(String pin) {
    if (_currentStep == SetPinStep.enter) {
      setState(() {
        _firstPin = pin;
        _currentStep = SetPinStep.confirm;
        _pinController.clear();
      });
    } else {
      if (_firstPin == pin) {
        _savePinAndProceed(pin);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("pin_pinsDoNotMatch".tr())),
        );
        setState(() {
          _firstPin = '';
          _currentStep = SetPinStep.enter;
          _pinController.clear();
        });
      }
    }
  }
  Future<void> _savePinAndProceed(String pin) async {
    final storage = ref.read(secureStorageProvider);
    await storage.setPin(pin);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("pin_pinSetSuccess".tr())),
    );

    await BiometricHelper.offerEnrollmentIfNeeded(context, storage);
    if (!mounted) return;

    _navigateAfterSetup(context);
  }
  void _navigateAfterSetup(BuildContext dialogOrScreenContext) {
    if (Navigator.of(dialogOrScreenContext).canPop()) {
      Navigator.of(dialogOrScreenContext).pop();
    }

    if (widget.isInitialSetup) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
            (route) => false,
      );
    } else {
      Navigator.of(context).pop();
    }
  }
  String _getTitle() {
    switch (_currentStep) {
      case SetPinStep.enter:
        return "pin_enterNewPin".tr();
      case SetPinStep.confirm:
        return "pin_confirmNewPin".tr();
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
          theme.brightness == Brightness.dark ? Colors.white : Colors.black),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.transparent),
      ),
    );


    return Scaffold(
      appBar: AppBar(
        title: Text("pin_setupTitle".tr()),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 1),
              Text(
                _getTitle(),
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Form(
                key: _formKey,
                child: Pinput(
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
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}