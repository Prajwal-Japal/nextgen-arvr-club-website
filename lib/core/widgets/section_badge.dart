import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class SectionBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const SectionBadge({super.key, required this.label, this.icon = Icons.bolt, this.color = AppColors.cyan});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: color.withValues(alpha: .1), border: Border.all(color: color.withValues(alpha: .35)), borderRadius: BorderRadius.zero),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 14, color: color), const SizedBox(width: 7), Text(label.toUpperCase(), style: AppTextStyles.overline.copyWith(color: color))]),
      );
}
