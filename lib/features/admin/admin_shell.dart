import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../services/admin_auth_service.dart';

class _AdminNavItem { final String label; final IconData icon; final String path; const _AdminNavItem(this.label, this.icon, this.path); }
const _adminNav = [
  _AdminNavItem('Dashboard', Icons.dashboard_outlined, '/admin/dashboard'),
  _AdminNavItem('Members & applications', Icons.people_outline, '/admin/members'),
  _AdminNavItem('Events', Icons.event_outlined, '/admin/events'),
  _AdminNavItem('E-sports operations', Icons.sports_esports_outlined, '/admin/esports'),
  _AdminNavItem('Feedback & ratings', Icons.forum_outlined, '/admin/feedback'),
  _AdminNavItem('Admin settings', Icons.tune_outlined, '/admin/settings'),
];

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 860;
    final path = GoRouterState.of(context).matchedLocation;
    final sidebar = _Sidebar(path: path);
    if (mobile) {
      return Scaffold(backgroundColor: AppColors.background, appBar: AppBar(title: Text('NEXTGEN / ADMIN', style: AppTextStyles.bodyStrong), actions: [IconButton(icon: const Icon(Icons.public), onPressed: () => context.go('/'))]), drawer: Drawer(backgroundColor: AppColors.surface, child: sidebar), body: SafeArea(child: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child)));
    }
    return Scaffold(backgroundColor: AppColors.background, body: Row(children: [SizedBox(width: 252, child: sidebar), Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(28, 28, 28, 48), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: child)))]));
  }
}

class _Sidebar extends StatelessWidget {
  final String path;
  const _Sidebar({required this.path});
  @override
  Widget build(BuildContext context) => Container(color: AppColors.surface, padding: const EdgeInsets.fromLTRB(14, 22, 14, 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Row(children: [Container(width: 34, height: 34, decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(9)), child: const Icon(Icons.view_in_ar, size: 18, color: Colors.white)), const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('NEXTGEN', style: AppTextStyles.bodyStrong), Text('OPERATIONS', style: AppTextStyles.caption)])])),
    const SizedBox(height: 30), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('WORKSPACE', style: AppTextStyles.overline)), const SizedBox(height: 8),
    ..._adminNav.map((item) { final active = path == item.path; return Padding(padding: const EdgeInsets.only(bottom: 3), child: ListTile(dense: true, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)), tileColor: active ? AppColors.cyan.withValues(alpha: .1) : Colors.transparent, leading: Icon(item.icon, size: 19, color: active ? AppColors.cyan : AppColors.textSecondary), title: Text(item.label, style: TextStyle(color: active ? AppColors.cyan : AppColors.textSecondary, fontSize: 12.5, fontWeight: active ? FontWeight.w700 : FontWeight.w500)), onTap: () { Navigator.of(context).maybePop(); context.go(item.path); })); }),
    const Spacer(), const Divider(), const SizedBox(height: 8),
    ListTile(dense: true, leading: const Icon(Icons.public, size: 18), title: const Text('Public site'), onTap: () => context.go('/')),
    ListTile(dense: true, leading: const Icon(Icons.logout, size: 18, color: AppColors.red), title: const Text('Logout', style: TextStyle(color: AppColors.red)), onTap: () async { await AdminAuthService.logout(); if (context.mounted) context.go('/admin/login'); }),
  ]));
}
