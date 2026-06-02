// lib/features/authentication/presentation/screens/legal/terms_screen.dart

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _isUrlLoaded = false;

  @override
  void initState() {
    super.initState();
    // Controllerni yaratamiz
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
    // Context'ga faqat widget to'liq qurilgandan keyin murojaat qilamiz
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
        url = 'https://salomsalor939-arch.github.io/barberpro/terms-of-service-uz.html';
        break;
      case 'ru':
        url = 'https://salomsalor939-arch.github.io/barberpro/terms-of-service-ru.html';
        break;
      case 'en':
      default:
        url = 'https://salomsalor939-arch.github.io/barberpro/terms-of-service-en.html';
        break;
    }

    _controller.loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("terms_title".tr()),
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