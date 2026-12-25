import 'dart:math';

import 'package:flutter/material.dart';

/// Overlay efek salju lembut untuk tema Edisi Spesial Natal.
class ChristmasSnowOverlay extends StatefulWidget {
  const ChristmasSnowOverlay({super.key});

  @override
  State<ChristmasSnowOverlay> createState() => _ChristmasSnowOverlayState();
}

class _ChristmasSnowOverlayState extends State<ChristmasSnowOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  late final List<_Snowflake> _flakes = _generateFlakes();

  static List<_Snowflake> _generateFlakes() {
    final random = Random(2512);
    return List<_Snowflake>.generate(32, (index) {
      return _Snowflake(
        xOffset: random.nextDouble(),
        yOffset: random.nextDouble(),
        radius: 1.6 + random.nextDouble() * 2.6,
        speedCycles: 1 + random.nextInt(3),
        swayCycles: 1 + random.nextInt(2),
        swayAmplitude: 8.0 + random.nextDouble() * 14.0,
        phase: random.nextDouble() * 2 * pi,
        opacity: 0.35 + random.nextDouble() * 0.45,
        isGoldGlint: index % 6 == 0,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return SizedBox.expand(
              child: CustomPaint(
                painter: _SnowPainter(
                  flakes: _flakes,
                  progress: _controller.value,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Snowflake {
  const _Snowflake({
    required this.xOffset,
    required this.yOffset,
    required this.radius,
    required this.speedCycles,
    required this.swayCycles,
    required this.swayAmplitude,
    required this.phase,
    required this.opacity,
    required this.isGoldGlint,
  });

  final double xOffset;
  final double yOffset;
  final double radius;
  final int speedCycles;
  final int swayCycles;
  final double swayAmplitude;
  final double phase;
  final double opacity;
  final bool isGoldGlint;
}

class _SnowPainter extends CustomPainter {
  const _SnowPainter({
    required this.flakes,
    required this.progress,
  });

  final List<_Snowflake> flakes;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()..style = PaintingStyle.fill;

    for (final flake in flakes) {
      final yNorm = (flake.yOffset + progress * flake.speedCycles) % 1.0;
      final y = yNorm * (size.height + 24) - 12;
      final sway = sin((progress * flake.swayCycles * 2 * pi) + flake.phase) *
          flake.swayAmplitude;
      final x = (flake.xOffset * size.width + sway) % size.width;

      if (flake.isGoldGlint) {
        final twinkle = 0.55 +
            0.45 * sin((progress * 4 * pi) + flake.phase);
        paint.color = const Color(0xFFE6B84C)
            .withValues(alpha: (flake.opacity * twinkle).clamp(0.15, 0.9));
        _drawFourPointStar(canvas, Offset(x, y), flake.radius * 1.45, paint);
      } else {
        paint.color = Colors.white.withValues(alpha: flake.opacity);
        canvas.drawCircle(Offset(x, y), flake.radius, paint);
      }
    }
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.35;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
