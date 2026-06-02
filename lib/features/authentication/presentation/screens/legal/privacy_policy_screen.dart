// lib/features/authentication/presentation/screens/legal/privacy_policy_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isUrlLoaded = false;

  @override
  void initState() {
    super.initState();
    // Controllerni initState'da yaratamiz (lekin hali url yuklamaymiz)
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Context shu yerda xavfsiz ishlatiladi
    if (!_isUrlLoaded) {
      _loadContent();
      _isUrlLoaded = true;
    }
  }

  void _loadContent() {
    final langCode = context.locale.languageCode;
    final String url;

    switch (langCode) {
      case 'uz':
        url = 'https://salomsalor939-arch.github.io/barberpro/privacy-policy-uz.html';
        break;
      case 'ru':
        url = 'https://salomsalor939-arch.github.io/barberpro/privacy-policy-ru.html';
        break;
      case 'en':
      default:
        url = 'https://salomsalor939-arch.github.io/barberpro/privacy-policy-en.html';
        break;
    }

    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("privacy_title".tr()),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}