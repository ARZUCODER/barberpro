import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class WebMockupWrapper extends StatelessWidget {
  final Widget child;
  const WebMockupWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 768) return child;

        final totalH = (constraints.maxHeight - 40).clamp(480.0, 920.0);
        const bezel = 10.0;
        final innerH = totalH - bezel * 2;
        final innerW = innerH * (390.0 / 800.0);

        final baseMq = MediaQuery.of(context);
        final phoneMq = baseMq.copyWith(
          size: Size(innerW, innerH),
          padding: EdgeInsets.zero,
          viewPadding: EdgeInsets.zero,
          viewInsets: EdgeInsets.zero,
        );

        return Container(
          color: const Color(0xFF050508),
          alignment: Alignment.center,
          child: Container(
            width: innerW + bezel * 2,
            height: totalH,
            padding: const EdgeInsets.all(bezel),
            decoration: BoxDecoration(
              color: const Color(0xFF111114),
              borderRadius: BorderRadius.circular(52),
              border: Border.all(color: Colors.white.withOpacity(0.16), width: 1.5),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 60, spreadRadius: 8),
                BoxShadow(color: const Color(0xFFD4A843).withOpacity(0.12), blurRadius: 90, spreadRadius: 4),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(42),
              child: SizedBox(
                width: innerW,
                height: innerH,
                child: MediaQuery(data: phoneMq, child: child),
              ),
            ),
          ),
        );
      },
    );
  }
}
