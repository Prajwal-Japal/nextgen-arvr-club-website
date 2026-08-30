import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// The dark bordered card used everywhere: member cards, event cards,
/// stat tiles, form containers.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? highlightColor;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlightColor ?? AppColors.border,
          width: highlightColor != null ? 1.4 : 1,
        ),
      ),
      child: child,
    );
  }
}
