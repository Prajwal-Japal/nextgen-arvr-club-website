import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Stable interactive RGB background.
/// The lights drift smoothly, respond to the pointer, and remain clipped to
/// the canvas so the background never stretches or produces broken geometry.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  Offset _pointer = const Offset(.5, .5);

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onHover: (event) {
        final size = MediaQuery.sizeOf(context);
        if (size.width <= 0 || size.height <= 0) return;
        setState(() {
          _pointer = Offset(
            (event.localPosition.dx / size.width).clamp(0.0, 1.0).toDouble(),
            (event.localPosition.dy / size.height).clamp(0.0, 1.0).toDouble(),
          );
        });
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) => CustomPaint(
          painter: _SmoothRgbPainter(
            progress: _animation.value,
            pointer: _pointer,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _SmoothRgbPainter extends CustomPainter {
  final double progress;
  final Offset pointer;

  const _SmoothRgbPainter({required this.progress, required this.pointer});

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = AppColors.background);

    canvas.save();
    canvas.clipRect(bounds);

    final time = progress * math.pi * 2;
    final pointerX = (pointer.dx - .5) * size.width * .06;
    final pointerY = (pointer.dy - .5) * size.height * .05;

    _drawLight(
      canvas,
      size,
      center: Offset(
        size.width * .72 + math.sin(time * .8) * size.width * .08 + pointerX,
        size.height * .25 + math.cos(time * .65) * size.height * .07 + pointerY,
      ),
      radius: math.min(size.width, size.height) * .46,
      color: AppColors.cyan,
    );
    _drawLight(
      canvas,
      size,
      center: Offset(
        size.width * .2 +
            math.cos(time * .55 + 1.8) * size.width * .09 +
            pointerX * .6,
        size.height * .66 +
            math.sin(time * .7 + 1.2) * size.height * .08 +
            pointerY * .7,
      ),
      radius: math.min(size.width, size.height) * .42,
      color: AppColors.purple,
    );
    _drawLight(
      canvas,
      size,
      center: Offset(
        size.width * .84 +
            math.sin(time * .42 + 2.8) * size.width * .1 +
            pointerX * .45,
        size.height * .78 +
            math.cos(time * .58 + 1.3) * size.height * .06 +
            pointerY * .5,
      ),
      radius: math.min(size.width, size.height) * .3,
      color: AppColors.pink,
    );

    _drawSoftCurves(canvas, size, time, pointerX, pointerY);
    _drawSubtleGrid(canvas, size, pointerY);
    _drawParticles(canvas, size, time, pointerX, pointerY);
    _drawVignette(canvas, size);

    canvas.restore();
  }

  void _drawLight(
    Canvas canvas,
    Size size, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: .14),
          color.withValues(alpha: .055),
          Colors.transparent,
        ],
        stops: const [0, .4, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, glow);

    final highlight = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: .18),
          color.withValues(alpha: .08),
          Colors.transparent
        ],
        stops: const [0, .16, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius * .27));
    canvas.drawCircle(center, radius * .27, highlight);
  }

  void _drawSoftCurves(
    Canvas canvas,
    Size size,
    double time,
    double pointerX,
    double pointerY,
  ) {
    final colors = [AppColors.cyan, AppColors.purple, AppColors.pink];
    for (var line = 0; line < 3; line++) {
      final path = Path();
      final yBase = size.height * (.24 + line * .17) + pointerY;
      for (var i = 0; i <= 32; i++) {
        final x = size.width * i / 32;
        final wave = math.sin(time * (.55 + line * .08) + i * .28 + line) *
            (12 + line * 4);
        final y = yBase + wave + math.sin(time * .25 + i * .13) * 10;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0 + line * .25
          ..color = colors[line].withValues(alpha: .14)
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              colors[line].withValues(alpha: .42),
              Colors.transparent
            ],
          ).createShader(Rect.fromLTWH(pointerX, 0, size.width, size.height)),
      );
    }
  }

  void _drawSubtleGrid(Canvas canvas, Size size, double pointerY) {
    final horizon = size.height * .73 + pointerY * .05;
    final paint = Paint()
      ..color = AppColors.border.withValues(alpha: .13)
      ..strokeWidth = .6;

    for (var i = -12; i <= 12; i++) {
      final bottomX = size.width / 2 + i * size.width / 12;
      canvas.drawLine(
        Offset(size.width / 2, horizon),
        Offset(bottomX, size.height),
        paint,
      );
    }
    for (var i = 0; i < 9; i++) {
      final t = i / 9;
      final y = horizon + math.pow(t, 2.4).toDouble() * (size.height - horizon);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawParticles(
    Canvas canvas,
    Size size,
    double time,
    double pointerX,
    double pointerY,
  ) {
    final paint = Paint();
    for (var i = 0; i < 28; i++) {
      final x = (i * 113.0 + pointerX * .3) % size.width;
      final y = (i * 79.0 + time * 18 + pointerY * .2) % size.height;
      paint.color = (i.isEven ? AppColors.cyan : AppColors.purple)
          .withValues(alpha: i % 5 == 0 ? .35 : .14);
      canvas.drawCircle(Offset(x, y), i % 5 == 0 ? 1.25 : .65, paint);
    }
  }

  void _drawVignette(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        radius: 1.15,
        colors: [Colors.transparent, Colors.black.withValues(alpha: .42)],
        stops: const [.52, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant _SmoothRgbPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.pointer != pointer;
}
