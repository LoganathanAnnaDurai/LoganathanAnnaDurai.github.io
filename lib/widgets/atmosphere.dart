import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_theme.dart';

class Atmosphere extends StatefulWidget {
  const Atmosphere({super.key});

  @override
  State<Atmosphere> createState() => _AtmosphereState();
}

class _AtmosphereState extends State<Atmosphere> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _AtmospherePainter(_controller.value, palette),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  _AtmospherePainter(this.t, this.palette);

  final double t;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.bg);

    void orb(Offset center, double radius, Color color) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }

    final drift = math.sin(t * math.pi * 2);
    final drift2 = math.cos(t * math.pi * 2);

    orb(
      Offset(size.width * 0.18 + drift * 36, size.height * 0.16 + drift2 * 24),
      size.shortestSide * 0.42,
      palette.orbTeal,
    );
    orb(
      Offset(size.width * 0.86 + drift2 * 28, size.height * 0.12 + drift * 18),
      size.shortestSide * 0.34,
      palette.orbGold,
    );
    orb(
      Offset(size.width * 0.72 + drift * 22, size.height * 0.78 + drift2 * 30),
      size.shortestSide * 0.38,
      palette.orbTeal,
    );

    final grid = Paint()
      ..color = palette.grid
      ..strokeWidth = 1;
    const step = 56.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) {
    return oldDelegate.t != t || oldDelegate.palette != palette;
  }
}
