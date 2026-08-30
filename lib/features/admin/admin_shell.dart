import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_auth_service.dart';
import '../../utils/responsive.dart';

class _AdminNavItem {
  final String label;
  final IconData icon;
  final String path;
  const _AdminNavItem(this.label, this.icon, this.path);
}

const _adminNav = [
  _AdminNavItem('Dashboard', Icons.dashboard, '/admin/dashboard'),
  _AdminNavItem('Members & Applications', Icons.people, '/admin/members'),
  _AdminNavItem('Events', Icons.event, '/admin/events'),
  _AdminNavItem('E-Sports Operations', Icons.sports_esports, '/admin/esports'),
  _AdminNavItem('Feedback & Ratings', Icons.forum, '/admin/feedback'),
  _AdminNavItem('Admin Settings', Icons.tune, '/admin/settings'),
];

/// Wraps every /admin/* page with the sidebar. Route protection itself
/// happens in app_router.dart's redirect - by the time this widget
/// builds, the user is guaranteed to be signed in as the fixed
/// "admin" identity.
class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final currentPath = GoRouterState.of(context).matchedLocation;

    final sidebar = Container(
      width: 260,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child:
                    const Icon(Icons.view_in_ar, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('NEXTGEN ADMIN', style: AppTextStyles.bodyStrong),
                    Text('CONTROL PANEL', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ..._adminNav.map((item) {
            final active = currentPath == item.path;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: active
                    ? AppColors.cyan.withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.go(item.path),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    child: Row(
                      children: [
                        Icon(item.icon,
                            size: 18,
                            color: active
                                ? AppColors.cyan
                                : AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.label,
                            style: TextStyle(
                              color: active
                                  ? AppColors.cyan
                                  : AppColors.textSecondary,
                              fontWeight:
                                  active ? FontWeight.w600 : FontWeight.w400,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const Spacer(),
          const Divider(color: AppColors.border),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.open_in_new,
                size: 16, color: AppColors.textSecondary),
            label: const Text('Public Site',
                style: TextStyle(color: AppColors.textSecondary)),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await AdminAuthService.logout();
              if (context.mounted) context.go('/admin/login');
            },
            icon: const Icon(Icons.logout, size: 16, color: AppColors.red),
            label: const Text('Logout', style: TextStyle(color: AppColors.red)),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.red)),
          ),
        ],
      ),
    );

    if (isMobile) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          title: const Text('NextGen Admin'),
        ),
        drawer: Drawer(child: sidebar),
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          sidebar,
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
