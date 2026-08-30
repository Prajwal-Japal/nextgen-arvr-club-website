import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../../utils/responsive.dart';
import 'gradient_button.dart';

class _NavItem {
  final String label;
  final String path;
  const _NavItem(this.label, this.path);
}

const _navItems = [
  _NavItem('Home', '/'),
  _NavItem('About', '/about'),
  _NavItem('Join Club', '/join'),
  _NavItem('Events', '/events'),
  _NavItem('Members', '/members'),
  _NavItem('E-Sports Hub', '/esports'),
  _NavItem('Feedback', '/feedback'),
  _NavItem('Contact', '/contact'),
];

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavbar({super.key});

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).matchedLocation;
    final isMobile = Responsive.isMobile(context);

    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: isMobile ? 16 : 32, vertical: 14),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => context.go('/'),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradientPrimary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.view_in_ar,
                      size: 18, color: Colors.white),
                ),
                const SizedBox(width: 10),
                if (!isMobile)
                  RichText(
                    text: TextSpan(
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                      children: [
                        const TextSpan(
                            text: 'NEXTGEN ',
                            style: TextStyle(color: AppColors.textPrimary)),
                        TextSpan(
                            text: 'AR/VR',
                            style: TextStyle(color: AppColors.cyan)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          if (!isMobile)
            Row(
              children: _navItems.map((item) {
                final active = currentPath == item.path;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: InkWell(
                    onTap: () => context.go(item.path),
                    child: Text(
                      item.label,
                      style: TextStyle(
                        color:
                            active ? AppColors.cyan : AppColors.textSecondary,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(width: 16),
          if (!isMobile)
            TextButton.icon(
              onPressed: () => context.go('/admin/login'),
              icon: const Icon(Icons.shield_outlined,
                  size: 16, color: AppColors.textSecondary),
              label: const Text('Admin',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
          const SizedBox(width: 12),
          GradientButton(
            label: isMobile ? 'Apply' : 'Apply Now',
            icon: Icons.arrow_forward,
            onPressed: () => context.go('/join'),
          ),
          if (isMobile) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.menu, color: AppColors.textPrimary),
              onPressed: () => _openMobileMenu(context),
            ),
          ],
        ],
      ),
    );
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ..._navItems.map((item) => ListTile(
                  title: Text(item.label,
                      style: const TextStyle(color: AppColors.textPrimary)),
                  onTap: () {
                    Navigator.pop(context);
                    context.go(item.path);
                  },
                )),
            ListTile(
              leading: const Icon(Icons.shield_outlined,
                  color: AppColors.textSecondary),
              title: const Text('Admin',
                  style: TextStyle(color: AppColors.textSecondary)),
              onTap: () {
                Navigator.pop(context);
                context.go('/admin/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(66);
}
