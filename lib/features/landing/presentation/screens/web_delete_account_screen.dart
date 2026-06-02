import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

class WebDeleteAccountScreen extends StatefulWidget {
  const WebDeleteAccountScreen({super.key});

  @override
  State<WebDeleteAccountScreen> createState() => _WebDeleteAccountScreenState();
}

class _WebDeleteAccountScreenState extends State<WebDeleteAccountScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;
  String _lang = 'uz';

  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Sign in with phone + password (synthetic email), then delete.
  Future<void> _deleteWithPassword() async {
    final phone = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (phone.length < 9 || _passwordController.text.length < 6) {
      _showError(_t('invalid_credentials'));
      return;
    }
    setState(() => _isLoading = true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: '998$phone@barberpro.app',
        password: _passwordController.text,
      );
      await _performDeletion(cred.user);
    } on FirebaseAuthException catch (_) {
      _showError(_t('invalid_credentials'));
    } catch (e) {
      _showError("${_t('error')}: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Sign in with Google (popup), then delete.
  Future<void> _deleteWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final cred = await _auth.signInWithPopup(GoogleAuthProvider());
      await _performDeletion(cred.user);
    } catch (e) {
      _showError("${_t('error')}: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _performDeletion(User? user) async {
    if (user == null) return;
    // Prefer the Cloud Function (cleans up bookings, storage, etc.);
    // fall back to a direct delete if it is unavailable.
    try {
      await FirebaseFunctions.instance.httpsCallable('deleteAccountFully').call();
    } catch (_) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
      } catch (_) {}
      await user.delete();
    }
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(_t('deleted_title')),
          content: Text(_t('deleted_body')),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: Text(_t('home')),
            )
          ],
        ),
      );
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  String _t(String key) {
    const strings = {
      'uz': {
        'title': "Hisobni O'chirish",
        'warning': "DIQQAT",
        'warning_body': "Bu amalni ortga qaytarib bo'lmaydi. Barcha ma'lumotlaringiz o'chib ketadi.",
        'phone_label': "Telefon raqamingiz (901234567)",
        'password_label': "Parol",
        'confirm_delete': "Tasdiqlash va O'chirish",
        'google_delete': "Google bilan kirib o'chirish",
        'or': "yoki",
        'deleted_title': "Hisob o'chirildi",
        'deleted_body': "Sizning hisobingiz va barcha ma'lumotlaringiz muvaffaqiyatli o'chirildi.",
        'home': "Bosh sahifaga",
        'error': "Xatolik",
        'invalid_credentials': "Telefon raqam yoki parol noto'g'ri.",
      },
      'en': {
        'title': "Delete Account",
        'warning': "WARNING",
        'warning_body': "This action cannot be undone. All your data will be permanently deleted.",
        'phone_label': "Your phone number (901234567)",
        'password_label': "Password",
        'confirm_delete': "Confirm & Delete",
        'google_delete': "Sign in with Google & Delete",
        'or': "or",
        'deleted_title': "Account Deleted",
        'deleted_body': "Your account and all associated data have been successfully deleted.",
        'home': "Go to Home",
        'error': "Error",
        'invalid_credentials': "Incorrect phone number or password.",
      },
      'ru': {
        'title': "Удаление аккаунта",
        'warning': "ВНИМАНИЕ",
        'warning_body': "Это действие нельзя отменить. Все ваши данные будут безвозвратно удалены.",
        'phone_label': "Ваш номер телефона (901234567)",
        'password_label': "Пароль",
        'confirm_delete': "Подтвердить и удалить",
        'google_delete': "Войти через Google и удалить",
        'or': "или",
        'deleted_title': "Аккаунт удалён",
        'deleted_body': "Ваш аккаунт и все связанные данные были успешно удалены.",
        'home': "На главную",
        'error': "Ошибка",
        'invalid_credentials': "Неверный номер телефона или пароль.",
      },
    };
    return strings[_lang]?[key] ?? strings['uz']![key]!;
  }

  OutlineInputBorder get _enabledBorder => OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
      );
  static const _focusedBorder = OutlineInputBorder(
    borderSide: BorderSide(color: Color(0xFFD4AF37)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(_t('title'), style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: DropdownButton<String>(
              value: _lang,
              dropdownColor: const Color(0xFF1A1A1A),
              underline: const SizedBox(),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: const [
                DropdownMenuItem(value: 'uz', child: Text("O'zbek")),
                DropdownMenuItem(value: 'en', child: Text("English")),
                DropdownMenuItem(value: 'ru', child: Text("Русский")),
              ],
              onChanged: (v) => setState(() => _lang = v!),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF111111),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withOpacity(0.3), width: 1),
              ),
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 36),
                  ),
                  Text(
                    _t('warning'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _t('warning_body'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, color: Colors.white60, height: 1.5),
                  ),
                  const SizedBox(height: 32),

                  // Phone + password
                  TextField(
                    controller: _phoneController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: _t('phone_label'),
                      labelStyle: const TextStyle(color: Colors.white54),
                      prefixText: "+998 ",
                      prefixStyle: const TextStyle(color: Colors.white),
                      border: const OutlineInputBorder(),
                      enabledBorder: _enabledBorder,
                      focusedBorder: _focusedBorder,
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: _t('password_label'),
                      labelStyle: const TextStyle(color: Colors.white54),
                      border: const OutlineInputBorder(),
                      enabledBorder: _enabledBorder,
                      focusedBorder: _focusedBorder,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white54,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _deleteWithPassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                          : Text(_t('confirm_delete'), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),

                  // Divider with "or"
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(_t('or'), style: const TextStyle(color: Colors.white54)),
                        ),
                        Expanded(child: Divider(color: Colors.white.withOpacity(0.2))),
                      ],
                    ),
                  ),

                  // Google sign-in & delete
                  SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _deleteWithGoogle,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(color: Colors.white.withOpacity(0.3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                      label: Text(_t('google_delete'),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
