import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/application_model.dart';
import '../../models/member_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class AdminMembersScreen extends StatefulWidget {
  const AdminMembersScreen({super.key});

  @override
  State<AdminMembersScreen> createState() => _AdminMembersScreenState();
}

class _AdminMembersScreenState extends State<AdminMembersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Members & Applications', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text(
            'Approve or reject applications, and manage the public members directory. '
            'Every row here can be deleted — nothing gets stuck as permanent dummy data.',
            style: AppTextStyles.body),
        const SizedBox(height: 20),
        TabBar(
          controller: _tab,
          isScrollable: true,
          labelColor: AppColors.cyan,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.cyan,
          tabs: const [
            Tab(text: 'Applications'),
            Tab(text: 'Published Members'),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 900,
          child: TabBarView(
            controller: _tab,
            children: const [_ApplicationsTab(), _MembersTab()],
          ),
        ),
      ],
    );
  }
}

class _ApplicationsTab extends StatelessWidget {
  const _ApplicationsTab();

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return StreamBuilder<List<Application>>(
      stream: DataService.applicationsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final apps = snapshot.data!;
        if (apps.isEmpty) {
          return Text('No applications submitted yet.',
              style: AppTextStyles.body);
        }
        return SingleChildScrollView(
          child: Column(
            children: apps
                .map((a) => _ApplicationCard(app: a, isMobile: isMobile))
                .toList(),
          ),
        );
      },
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final Application app;
  final bool isMobile;
  const _ApplicationCard({required this.app, required this.isMobile});

  Color get _statusColor => app.status == 'approved'
      ? AppColors.green
      : app.status == 'rejected'
          ? AppColors.red
          : AppColors.amber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.fullName, style: AppTextStyles.h3),
                      Text('${app.rollNumber} • ${app.branch} • ${app.year}',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: _statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(app.status.toUpperCase(),
                      style: TextStyle(
                          color: _statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
                spacing: 6,
                runSpacing: 6,
                children: app.domains.map((d) => _tag(d)).toList()),
            const SizedBox(height: 10),
            Text(app.motivation,
                style: AppTextStyles.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Text('${app.email} • ${app.phone}', style: AppTextStyles.caption),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (app.status != 'approved')
                  _actionButton(
                      'Approve & Add to Members',
                      Icons.check,
                      AppColors.green,
                      () => DataService.approveAndCreateMember(app)),
                if (app.status != 'rejected')
                  _actionButton(
                      'Reject',
                      Icons.close,
                      AppColors.amber,
                      () => DataService.updateApplicationStatus(
                          app.id, 'rejected')),
                _actionButton('Delete Permanently', Icons.delete_outline,
                    AppColors.red, () => _confirmDelete(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete this application?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
            'This removes "${app.fullName}" permanently. This cannot be undone.',
            style: AppTextStyles.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              DataService.deleteApplication(app.id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: AppColors.cyan.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.cyan)),
      );

  Widget _actionButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12.5)),
      style: OutlinedButton.styleFrom(
          side: BorderSide(color: color.withValues(alpha: 0.5))),
    );
  }
}

class _MembersTab extends StatelessWidget {
  const _MembersTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Member>>(
      stream: DataService.membersStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final members = snapshot.data!;
        if (members.isEmpty) {
          return Text(
              'No published members yet. Approve an application to add one.',
              style: AppTextStyles.body);
        }
        return SingleChildScrollView(
          child: Column(
            children: members
                .map((m) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m.name, style: AppTextStyles.bodyStrong),
                                  Text(
                                      '${m.rollNumber} • ${m.role} • ${m.rank}',
                                      style: AppTextStyles.caption),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: AppColors.red),
                              onPressed: () => showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: AppColors.surface,
                                  title: const Text('Remove member?',
                                      style: TextStyle(
                                          color: AppColors.textPrimary)),
                                  content: Text(
                                      'This removes "${m.name}" from the public directory.',
                                      style: AppTextStyles.body),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel')),
                                    TextButton(
                                      onPressed: () {
                                        DataService.deleteMember(m.id);
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text('Remove',
                                          style:
                                              TextStyle(color: AppColors.red)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ))
                .toList(),
          ),
        );
      },
    );
  }
}
