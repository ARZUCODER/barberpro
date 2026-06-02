// lib/features/authentication/presentation/screens/add_phone_number_screen.dart

import 'package:barberpro/core/config/constants.dart';
import 'package:barberpro/features/authentication/presentation/screens/role_selection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddPhoneNumberScreen extends ConsumerStatefulWidget {
  const AddPhoneNumberScreen({super.key});

  @override
  ConsumerState<AddPhoneNumberScreen> createState() => _AddPhoneNumberScreenState();
}

class _AddPhoneNumberScreenState extends ConsumerState<AddPhoneNumberScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      final isEnabled = _phoneController.text.replaceAll(' ', '').length == 9;
      if (isEnabled != _isButtonEnabled) {
        setState(() => _isButtonEnabled = isEnabled);
      }
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _saveAndContinue() {
    if (_formKey.currentState!.validate()) {
      final fullNumber = "+998${_phoneController.text.replaceAll(' ', '')}";
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RoleSelectionScreen(phoneNumber: fullNumber),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text("addPhone_title".tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "addPhone_heading".tr(),
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  "addPhone_subtitle".tr(),
                  style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _phoneController,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, _PhoneNumberFormatter()],
                  style: const TextStyle(fontSize: 18, letterSpacing: 2),
                  decoration: InputDecoration(
                    prefixIcon: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                      child: Text("+998", style: TextStyle(fontSize: 18, color: theme.textTheme.bodyLarge?.color)),
                    ),
                    hintText: "99 999 99 99",
                  ),
                  validator: (value) {
                    if (value == null || value.replaceAll(' ', '').length < 9) {
                      return "auth_phoneInvalidError".tr();
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isButtonEnabled ? _saveAndContinue : null,
                  child: Text("common_continue".tr()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(' ', '');
    if (text.length > 9) return oldValue;
    String newText = '';
    if (text.isNotEmpty) newText += text.substring(0, text.length < 2 ? text.length : 2);
    if (text.length > 2) newText += ' ${text.substring(2, text.length < 5 ? text.length : 5)}';
    if (text.length > 5) newText += ' ${text.substring(5, text.length < 7 ? text.length : 7)}';
    if (text.length > 7) newText += ' ${text.substring(7)}';
    return TextEditingValue(text: newText, selection: TextSelection.collapsed(offset: newText.length));
  }
}