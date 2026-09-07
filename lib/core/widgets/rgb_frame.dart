import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class RgbFrame extends StatelessWidget {
  final Widget child; final EdgeInsetsGeometry padding; final double strokeWidth; final BorderRadius borderRadius;
  const RgbFrame({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.strokeWidth = 1.2, this.borderRadius = BorderRadius.zero});
  @override
  Widget build(BuildContext context) => CustomPaint(foregroundPainter: _RgbPainter(strokeWidth: strokeWidth, radius: borderRadius.topLeft.x), child: Padding(padding: padding, child: child));
}
class _RgbPainter extends CustomPainter {
  final double strokeWidth; final double radius;
  _RgbPainter({required this.strokeWidth, required this.radius});
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect.deflate(strokeWidth / 2), Radius.circular(radius)));
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = strokeWidth..shader = const LinearGradient(colors: [AppColors.cyan, AppColors.purple, AppColors.pink, AppColors.cyan]).createShader(rect);
    canvas.drawPath(path, paint);
    final accent = Paint()..color = AppColors.cyan.withValues(alpha: .22)..strokeWidth = strokeWidth * 3;
    canvas.drawLine(Offset(0, 8), Offset(0, size.height - 8), accent);
  }
  @override
  bool shouldRepaint(covariant _RgbPainter old) => old.strokeWidth != strokeWidth || old.radius != radius;
}
