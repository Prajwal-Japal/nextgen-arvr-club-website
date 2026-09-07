import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../models/application_model.dart';
import '../../models/member_model.dart';
import '../../models/event_model.dart';
import '../../models/feedback_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _DashboardData {
  final List<Member> members;
  final List<Application> applications;
  final List<ClubEvent> events;
  final List<SessionFeedback> feedback;
  _DashboardData(this.members, this.applications, this.events, this.feedback);
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final results = await Future.wait([
      DataService.getMembers(),
      DataService.getApplications(),
      DataService.getEvents(),
      DataService.getFeedback(),
    ]);
    return _DashboardData(
      results[0] as List<Member>,
      results[1] as List<Application>,
      results[2] as List<ClubEvent>,
      results[3] as List<SessionFeedback>,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text('Dashboard Overview', style: AppTextStyles.h1)),
            IconButton(
              tooltip: 'Refresh',
              onPressed: () => setState(() => _future = _load()),
              icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Club health, pending applicant queues, and event stats.',
            style: AppTextStyles.body),
        const SizedBox(height: 24),
        FutureBuilder<_DashboardData>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load dashboard:\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(color: AppColors.red));
            }
            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final data = snapshot.data!;
            final pending =
                data.applications.where((a) => a.status == 'pending').length;
            final avgRating = data.feedback.isEmpty
                ? 0.0
                : data.feedback.map((f) => f.average).reduce((a, b) => a + b) /
                    data.feedback.length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _statCard('Active Members', '${data.members.length}',
                        Icons.people, AppColors.cyan, isMobile),
                    _statCard('Pending Applications', '$pending',
                        Icons.person_add_alt, AppColors.purple, isMobile),
                    _statCard('Upcoming Events', '${data.events.length}',
                        Icons.event, AppColors.green, isMobile),
                    _statCard(
                        'Feedback Avg Score',
                        avgRating.toStringAsFixed(1),
                        Icons.star,
                        AppColors.pink,
                        isMobile),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Recent Applications', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                if (data.applications.isEmpty)
                  Text('No applications yet.', style: AppTextStyles.body)
                else
                  ...data.applications.take(5).map((a) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.fullName,
                                        style: AppTextStyles.bodyStrong),
                                    Text('${a.branch} • ${a.year}',
                                        style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                              _statusPill(a.status),
                            ],
                          ),
                        ),
                      )),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color, bool isMobile) {
    return SizedBox(
      width: isMobile ? double.infinity : 250,
      child: GlassCard(
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTextStyles.h2),
                Text(label, style: AppTextStyles.caption),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusPill(String status) {
    final color = status == 'approved'
        ? AppColors.green
        : status == 'rejected'
            ? AppColors.red
            : AppColors.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20)),
      child: Text(status.toUpperCase(),
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
