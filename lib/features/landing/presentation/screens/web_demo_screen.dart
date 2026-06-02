// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui;

import 'package:barberpro/core/widgets/shimmer_effects.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// URL of the main Flutter app deployed as web
const _kDemoUrl = 'https://barberpro-appp.web.app';
const _kViewId = 'barberpro-app-iframe';

bool _iframeRegistered = false;

void _ensureIframeRegistered() {
  if (_iframeRegistered) return;
  ui.platformViewRegistry.registerViewFactory(_kViewId, (int id) {
    return html.IFrameElement()
      ..src = _kDemoUrl
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%'
      ..setAttribute('allow', 'camera; microphone; geolocation')
      ..setAttribute('allowfullscreen', 'true');
  });
  _iframeRegistered = true;
}

class WebDemoScreen extends StatefulWidget {
  const WebDemoScreen({super.key});

  @override
  State<WebDemoScreen> createState() => _WebDemoScreenState();
}

class _WebDemoScreenState extends State<WebDemoScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _ensureIframeRegistered();
    // Simulate iframe load delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 768;

    if (!isDesktop) {
      // Mobile: full screen iframe
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)]),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.content_cut_rounded, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 8),
              Text('BarberPro Demo', style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        body: Stack(
          children: [
            const HtmlElementView(viewType: _kViewId),
            if (_loading) _LoadingOverlay(),
          ],
        ),
      );
    }

    // Desktop: phone mockup
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 16),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.content_cut_rounded, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              'BarberPro — Demo',
              style: GoogleFonts.manrope(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFD4A843).withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFD4A843).withOpacity(0.3)),
              ),
              child: Text(
                '✦ Live Preview',
                style: GoogleFonts.manrope(color: const Color(0xFFD4A843), fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Subtle background gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    const Color(0xFF8B5CF6).withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Drifting glitter background
          const Positioned.fill(
            child: GlitterOverlay(count: 28, color: Color(0xFFE8C76A)),
          ),
          // Phone mockup centered, responsive to viewport height + scrollable
          LayoutBuilder(
            builder: (context, constraints) {
              final availH = constraints.maxHeight;
              final mockupH = (availH - 44).clamp(480.0, 960.0);
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: availH),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _PhoneMockup(loading: _loading, totalHeight: mockupH),
                          const SizedBox(height: 10),
                          Text(
                            'Real ilovani sinab ko\'ring — barcha funksiyalar ishlaydi',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.manrope(color: Colors.white38, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PhoneMockup extends StatelessWidget {
  final bool loading;
  final double totalHeight;
  const _PhoneMockup({required this.loading, this.totalHeight = 840});

  @override
  Widget build(BuildContext context) {
    const notchH = 40.0;
    const homeH = 28.0;
    final screenH = totalHeight - notchH - homeH;
    final frameW = screenH * (375.0 / 760.0) + 16.0;

    return Container(
      width: frameW,
      height: totalHeight,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 60, spreadRadius: 10),
          BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.15), blurRadius: 80, spreadRadius: 5),
        ],
      ),
      child: Column(
        children: [
          // Notch area
          SizedBox(
            height: notchH,
            child: Center(
              child: Container(
                width: 100, height: 28,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(width: 10, height: 10, decoration: const BoxDecoration(color: Color(0xFF333333), shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Container(width: 50, height: 6, decoration: BoxDecoration(color: const Color(0xFF333333), borderRadius: BorderRadius.circular(3))),
                  ],
                ),
              ),
            ),
          ),
          // Screen
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              child: Stack(
                children: [
                  const HtmlElementView(viewType: _kViewId),
                  if (loading) _LoadingOverlay(),
                ],
              ),
            ),
          ),
          // Home indicator
          const SizedBox(
            height: 28,
            child: Center(
              child: SizedBox(
                width: 120, height: 5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A0F),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFD4A843), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.content_cut_rounded, color: Colors.white, size: 30),
            ),
            const SizedBox(height: 20),
            Text('BarberPro', style: GoogleFonts.manrope(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
            const SizedBox(height: 8),
            Text('Yuklanmoqda...', style: GoogleFonts.manrope(color: Colors.white38, fontSize: 13)),
            const SizedBox(height: 24),
            const SizedBox(
              width: 24, height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFD4A843),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
