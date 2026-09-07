import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'rgb_frame.dart';

class GlassCard extends StatelessWidget {
  final Widget child; final EdgeInsetsGeometry padding; final Color? highlightColor; final VoidCallback? onTap;
  const GlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(22), this.highlightColor, this.onTap});
  @override
  Widget build(BuildContext context) {
    final content = RgbFrame(padding: padding, child: DecoratedBox(decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: .94)), child: child));
    return onTap == null ? content : InkWell(onTap: onTap, child: content);
  }
}
