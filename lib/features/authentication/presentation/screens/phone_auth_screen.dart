import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/widgets/language_picker_widget.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/providers/auth_provider.dart';
import 'package:barberpro/features/authentication/presentation/screens/add_phone_number_screen.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:barberpro/features/authentication/presentation/screens/legal/privacy_policy_screen.dart';
import 'package:barberpro/features/authentication/presentation/screens/legal/terms_screen.dart';
import 'package:barberpro/features/authentication/presentation/screens/role_selection_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> with SingleTickerProviderStateMixin {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isButtonEnabled = false;
  bool _isGoogleLoading = false;
  bool _isRegister = false;
  bool _obscurePassword = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();

    void recompute() {
      final phoneOk = _phoneController.text.replaceAll(' ', '').length == 9;
      final passOk = _passwordController.text.length >= 6;
      final confirmOk =
          !_isRegister || _confirmController.text == _passwordController.text;
      final isEnabled = phoneOk && passOk && confirmOk;
      if (isEnabled != _isButtonEnabled) {
        setState(() => _isButtonEnabled = isEnabled);
      }
    }

    _phoneController.addListener(recompute);
    _passwordController.addListener(recompute);
    _confirmController.addListener(recompute);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegister = !_isRegister;
      _isButtonEnabled = false;
      _confirmController.clear();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final fullNumber = "+998${_phoneController.text.replaceAll(' ', '')}";
    final password = _passwordController.text;
    final notifier = ref.read(authProvider.notifier);
    if (_isRegister) {
      notifier.registerWithPassword(fullNumber, password, context);
    } else {
      notifier.signInWithPassword(fullNumber, password, context);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (user != null && mounted) {
        if (user.phoneNumber == null || user.phoneNumber!.isEmpty) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const AddPhoneNumberScreen()),
          );
          return;
        }
        final exists = await ref.read(firestoreServiceProvider).doesUserExist(user.uid);
        if (mounted) {
          if (exists) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const AuthWrapper()),
              (route) => false,
            );
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
              (route) => false,
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Google orqali kirishda xatolik: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authProvider);
    final size = MediaQuery.of(context).size;

    ref.listen<AuthState>(authProvider, (_, state) {
      if (state.errorKey != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorKey!.tr()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Stack(
        children: [
          // Background gradient blob
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withOpacity(isDark ? 0.05 : 0.08),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [const LanguagePickerWidget()],
                  ),
                ),

                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: size.height * 0.06),

                              // Logo
                              Center(
                                child: Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFD4A843), Color(0xFFE8C76A)],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.gold.withOpacity(0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.content_cut_rounded, color: Colors.black, size: 34),
                                ),
                              ),
                              const SizedBox(height: 28),

                              // Title
                              Text(
                                _isRegister
                                    ? "auth_registerTitle".tr()
                                    : "auth_loginTitle".tr(),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _isRegister
                                    ? "auth_registerSubtitle".tr()
                                    : "auth_loginSubtitle".tr(),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 36),

                              // Phone field
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                    width: 0.8,
                                  ),
                                  boxShadow: isDark
                                      ? []
                                      : [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 10,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                ),
                                child: TextFormField(
                                  controller: _phoneController,
                                  autofocus: false,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(12),
                                    _PhoneNumberFormatter(),
                                  ],
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 2,
                                    color: isDark ? AppColors.darkText : AppColors.lightText,
                                  ),
                                  decoration: InputDecoration(
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                                    prefixIcon: Container(
                                      padding: const EdgeInsets.only(left: 18, right: 12),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Text('🇺🇿', style: TextStyle(fontSize: 20)),
                                          const SizedBox(width: 8),
                                          Text(
                                            '+998',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w600,
                                              color: isDark ? AppColors.darkText : AppColors.lightText,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Container(width: 1, height: 20, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                                        ],
                                      ),
                                    ),
                                    hintText: "99 999 99 99",
                                    hintStyle: TextStyle(
                                      color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                      fontSize: 20,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.replaceAll(' ', '').length < 9) {
                                      return "auth_phoneInvalidError".tr();
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(height: 14),

                              // Password field
                              _PasswordField(
                                controller: _passwordController,
                                hint: "auth_password".tr(),
                                obscure: _obscurePassword,
                                onToggle: () => setState(
                                    () => _obscurePassword = !_obscurePassword),
                                isDark: isDark,
                                validator: (v) {
                                  if (v == null || v.length < 6) {
                                    return "auth_passwordTooShort".tr();
                                  }
                                  return null;
                                },
                                onSubmitted: _isRegister ? null : (_) => _submit(),
                              ),

                              // Confirm password (register only)
                              if (_isRegister) ...[
                                const SizedBox(height: 14),
                                _PasswordField(
                                  controller: _confirmController,
                                  hint: "auth_confirmPassword".tr(),
                                  obscure: _obscurePassword,
                                  onToggle: () => setState(() =>
                                      _obscurePassword = !_obscurePassword),
                                  isDark: isDark,
                                  validator: (v) {
                                    if (v != _passwordController.text) {
                                      return "auth_passwordsDoNotMatch".tr();
                                    }
                                    return null;
                                  },
                                  onSubmitted: (_) => _submit(),
                                ),
                              ],
                              const SizedBox(height: 20),

                              // Continue button
                              GradientButton(
                                text: _isRegister
                                    ? "auth_register".tr()
                                    : "auth_login".tr(),
                                onTap: (_isButtonEnabled && !authState.isLoading) ? _submit : null,
                                isLoading: authState.isLoading,
                              ),

                              const SizedBox(height: 16),

                              // Toggle between login / register
                              Center(
                                child: TextButton(
                                  onPressed: _toggleMode,
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: isDark
                                            ? AppColors.darkTextSecondary
                                            : AppColors.lightTextSecondary,
                                        fontSize: 14,
                                      ),
                                      children: [
                                        TextSpan(
                                            text: _isRegister
                                                ? "auth_haveAccount".tr()
                                                : "auth_noAccount".tr()),
                                        TextSpan(
                                          text: _isRegister
                                              ? "auth_login".tr()
                                              : "auth_register".tr(),
                                          style: const TextStyle(
                                            color: AppColors.gold,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      thickness: 0.8,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      "common_or".tr(),
                                      style: TextStyle(
                                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      thickness: 0.8,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Google button
                              GestureDetector(
                                onTap: _isGoogleLoading ? null : _signInWithGoogle,
                                child: Container(
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                      width: 0.8,
                                    ),
                                    boxShadow: isDark
                                        ? []
                                        : [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.04),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                  ),
                                  child: Center(
                                    child: _isGoogleLoading
                                        ? SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: AppColors.gold,
                                            ),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset(
                                                'assets/images/google_icon.png',
                                                width: 22,
                                                height: 22,
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                "auth_signInWithGoogle".tr(),
                                                style: TextStyle(
                                                  color: isDark ? AppColors.darkText : AppColors.lightText,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 40),

                              // Terms
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                                    fontSize: 12,
                                    height: 1.6,
                                  ),
                                  children: [
                                    TextSpan(text: "userDetails_terms_agree".tr()),
                                    TextSpan(
                                      text: "userDetails_terms_terms".tr(),
                                      style: TextStyle(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.gold,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () => Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => const TermsScreen()),
                                        ),
                                    ),
                                    TextSpan(text: "userDetails_terms_and".tr()),
                                    TextSpan(
                                      text: "userDetails_terms_privacy".tr(),
                                      style: TextStyle(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.w600,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.gold,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () => Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
                                        ),
                                    ),
                                    TextSpan(text: "userDetails_terms_consent".tr()),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final VoidCallback onToggle;
  final bool isDark;
  final String? Function(String?) validator;
  final void Function(String)? onSubmitted;

  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.obscure,
    required this.onToggle,
    required this.isDark,
    required this.validator,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.8,
        ),
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: TextInputType.visiblePassword,
        textInputAction:
            onSubmitted == null ? TextInputAction.next : TextInputAction.done,
        onFieldSubmitted: onSubmitted,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.darkText : AppColors.lightText,
        ),
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          prefixIcon: Icon(Icons.lock_outline_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
          suffixIcon: IconButton(
            icon: Icon(
              obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
            onPressed: onToggle,
          ),
          hintText: hint,
          hintStyle: TextStyle(
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        validator: validator,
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
    if (text.isNotEmpty) {
      newText += text.substring(0, text.length < 2 ? text.length : 2);
    }
    if (text.length > 2) {
      newText += ' ${text.substring(2, text.length < 5 ? text.length : 5)}';
    }
    if (text.length > 5) {
      newText += ' ${text.substring(5, text.length < 7 ? text.length : 7)}';
    }
    if (text.length > 7) {
      newText += ' ${text.substring(7)}';
    }

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
