import 'package:barberpro/core/services/secure_storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';

enum ChangePinStep { verify, enter, confirm }

class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  final _pinController = TextEditingController();
  ChangePinStep _currentStep = ChangePinStep.verify;
  String _firstPin = '';

  Future<void> _onPinCompleted(String pin) async {
    final secureStorage = ref.read(secureStorageProvider);

    switch (_currentStep) {
      case ChangePinStep.verify:
        final isCorrect = await secureStorage.verifyPin(pin);
        if (isCorrect) {
          setState(() {
            _currentStep = ChangePinStep.enter;
            _pinController.clear();
          });
        } else {
          _showError("pin_incorrectPin".tr());
          _pinController.clear();
        }
        break;
      case ChangePinStep.enter:
        setState(() {
          _firstPin = pin;
          _currentStep = ChangePinStep.confirm;
          _pinController.clear();
        });
        break;
      case ChangePinStep.confirm:
        if (_firstPin == pin) {
          await secureStorage.setPin(pin);
          _showSuccess("pin_pinChangeSuccess".tr());
          if (mounted) Navigator.of(context).pop();
        } else {
          _showError("pin_pinsDoNotMatch".tr());
          setState(() {
            _firstPin = '';
            _currentStep = ChangePinStep.enter;
            _pinController.clear();
          });
        }
        break;
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  String _getTitle() {
    switch (_currentStep) {
      case ChangePinStep.verify:
        return "pin_enterCurrentPin".tr();
      case ChangePinStep.enter:
        return "pin_enterNewPin".tr();
      case ChangePinStep.confirm:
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
        title: Text("pin_changeTitle".tr()),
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
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}