import 'dart:math' as math;
import 'package:flutter/material.dart';

class _SlidingGradientTransform extends GradientTransform {
  final double slide;
  const _SlidingGradientTransform(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * slide, 0.0, 0.0);
  }
}

class ShineSweep extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration pause;
  final double opacity;
  final bool enabled;

  const ShineSweep({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
    this.pause = const Duration(milliseconds: 2600),
    this.opacity = 0.45,
    this.enabled = true,
  });

  @override
  State<ShineSweep> createState() => _ShineSweepState();
}

class _ShineSweepState extends State<ShineSweep> {
  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final total = widget.duration + widget.pause;
    final fraction = widget.duration.inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Curves.linear,
      onEnd: () => setState(() {}),
      builder: (context, t, child) {
        final p = (t / fraction).clamp(0.0, 1.0);
        final slide = -1.5 + 3.0 * p;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            return LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.transparent,
                Colors.white.withOpacity(widget.opacity),
                Colors.transparent,
              ],
              stops: const [0.38, 0.5, 0.62],
              transform: _SlidingGradientTransform(slide),
            ).createShader(rect);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class GlitterOverlay extends StatefulWidget {
  final int count;
  final Color color;
  const GlitterOverlay({super.key, this.count = 18, this.color = const Color(0xFFE8C76A)});

  @override
  State<GlitterOverlay> createState() => _GlitterOverlayState();
}

class _GlitterOverlayState extends State<GlitterOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Spark> _sparks;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    _sparks = List.generate(
      widget.count,
      (_) => _Spark(
        baseX: rnd.nextDouble(),
        baseY: rnd.nextDouble(),
        phase: rnd.nextDouble(),
        size: 1.2 + rnd.nextDouble() * 2.4,
        drift: 1 + rnd.nextInt(2),
        twinkleCycles: 2 + rnd.nextInt(4),
        swayAmp: 0.012 + rnd.nextDouble() * 0.03,
      ),
    );
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => CustomPaint(
          painter: _GlitterPainter(_ctrl.value, _sparks, widget.color),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Spark {
  final double baseX;
  final double baseY;
  final double phase;
  final double size;
  final int drift;
  final int twinkleCycles;
  final double swayAmp;
  const _Spark({
    required this.baseX,
    required this.baseY,
    required this.phase,
    required this.size,
    required this.drift,
    required this.twinkleCycles,
    required this.swayAmp,
  });
}

class _GlitterPainter extends CustomPainter {
  final double t;
  final List<_Spark> sparks;
  final Color color;
  _GlitterPainter(this.t, this.sparks, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const twoPi = math.pi * 2;
    for (final s in sparks) {
      final y = (s.baseY - t * s.drift) % 1.0;
      final x = (s.baseX + s.swayAmp * math.sin(twoPi * (t * s.drift + s.phase))) % 1.0;
      final twinkle = (math.sin(twoPi * (t * s.twinkleCycles + s.phase)) + 1) / 2;
      final opacity = twinkle * 0.9;
      if (opacity < 0.04) continue;
      final center = Offset(x * size.width, y * size.height);
      final r = s.size * (0.6 + twinkle);
      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
      canvas.drawCircle(center, r, paint);
      final glow = Paint()
        ..color = color.withOpacity(opacity * 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(center, r * 2.4, glow);
    }
  }

  @override
  bool shouldRepaint(covariant _GlitterPainter old) => old.t != t;
}
