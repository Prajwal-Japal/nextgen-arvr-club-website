import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'rgb_frame.dart';

class GradientButton extends StatelessWidget {
  final String label; final IconData? icon; final VoidCallback? onPressed; final bool loading; final Gradient gradient;
  const GradientButton({super.key, required this.label, this.icon, required this.onPressed, this.loading = false, this.gradient = AppColors.gradientPrimary});
  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    return RgbFrame(padding: EdgeInsets.zero, strokeWidth: 1, child: DecoratedBox(decoration: BoxDecoration(color: disabled ? AppColors.surfaceRaised : AppColors.surfaceAlt), child: ElevatedButton.icon(
      onPressed: disabled ? null : onPressed,
      icon: loading ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cyan)) : Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, disabledBackgroundColor: Colors.transparent, shadowColor: Colors.transparent, foregroundColor: disabled ? AppColors.textMuted : AppColors.textPrimary, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
    )));
  }
}
