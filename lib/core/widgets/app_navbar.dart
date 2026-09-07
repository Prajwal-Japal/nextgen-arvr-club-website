import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'gradient_button.dart';

class _NavItem { final String label; final String path; const _NavItem(this.label, this.path); }
const _navItems = [
  _NavItem('Home', '/'), _NavItem('About', '/about'), _NavItem('Join Club', '/join'),
  _NavItem('Events', '/events'), _NavItem('Members', '/members'), _NavItem('E-Sports', '/esports'),
  _NavItem('Feedback', '/feedback'), _NavItem('Contact', '/contact'),
];

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavbar({super.key});
  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 1180;
    final current = GoRouterState.of(context).matchedLocation;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 32, vertical: 12),
      decoration: const BoxDecoration(color: AppColors.background, border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(children: [
        InkWell(onTap: () => context.go('/'), borderRadius: BorderRadius.circular(10), child: Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.view_in_ar, size: 19, color: Colors.white)),
          if (!compact) ...[const SizedBox(width: 10), RichText(text: const TextSpan(style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15), children: [TextSpan(text: 'NEXTGEN ', style: TextStyle(color: AppColors.textPrimary)), TextSpan(text: 'AR/VR', style: TextStyle(color: AppColors.cyan))]))],
        ])),
        const Spacer(),
        if (!compact) ...[
          Flexible(child: Row(mainAxisAlignment: MainAxisAlignment.end, children: _navItems.map((item) {
            final active = current == item.path;
            return Padding(padding: const EdgeInsets.symmetric(horizontal: 7), child: InkWell(onTap: () => context.go(item.path), child: Text(item.label, style: TextStyle(color: active ? AppColors.cyan : AppColors.textSecondary, fontWeight: active ? FontWeight.w700 : FontWeight.w500, fontSize: 12.5))));
          }).toList())),
          const SizedBox(width: 14),
          TextButton.icon(onPressed: () => context.go('/admin/login'), icon: const Icon(Icons.shield_outlined, size: 16), label: const Text('Admin')),
        ],
        const SizedBox(width: 8),
        GradientButton(label: compact ? 'Apply' : 'Apply now', icon: Icons.arrow_forward, onPressed: () => context.go('/join')),
        if (compact) ...[const SizedBox(width: 4), IconButton(icon: const Icon(Icons.menu), onPressed: () => _openMenu(context))],
      ]),
    );
  }
  void _openMenu(BuildContext context) => showModalBottomSheet(context: context, backgroundColor: AppColors.surface, builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
    ..._navItems.map((item) => ListTile(title: Text(item.label), onTap: () { Navigator.pop(context); context.go(item.path); })),
    ListTile(leading: const Icon(Icons.shield_outlined), title: const Text('Admin'), onTap: () { Navigator.pop(context); context.go('/admin/login'); }),
  ])));
  @override
  Size get preferredSize => const Size.fromHeight(64);
}
