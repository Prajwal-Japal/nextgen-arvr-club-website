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

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dashboard Overview', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text(
            'Real-time club health, pending applicant queues, and event stats.',
            style: AppTextStyles.body),
        const SizedBox(height: 24),
        StreamBuilder<List<Member>>(
          stream: DataService.membersStream(),
          builder: (context, memberSnap) {
            return StreamBuilder<List<Application>>(
              stream: DataService.applicationsStream(),
              builder: (context, appSnap) {
                return StreamBuilder<List<ClubEvent>>(
                  stream: DataService.eventsStream(),
                  builder: (context, eventSnap) {
                    return StreamBuilder<List<SessionFeedback>>(
                      stream: DataService.feedbackStream(),
                      builder: (context, fbSnap) {
                        final members = memberSnap.data ?? [];
                        final applications = appSnap.data ?? [];
                        final events = eventSnap.data ?? [];
                        final feedback = fbSnap.data ?? [];
                        final pending = applications
                            .where((a) => a.status == 'pending')
                            .length;
                        final avgRating = feedback.isEmpty
                            ? 0.0
                            : feedback
                                    .map((f) => f.average)
                                    .reduce((a, b) => a + b) /
                                feedback.length;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                _statCard('Active Members', '${members.length}',
                                    Icons.people, AppColors.cyan, isMobile),
                                _statCard(
                                    'Pending Applications',
                                    '$pending',
                                    Icons.person_add_alt,
                                    AppColors.purple,
                                    isMobile),
                                _statCard('Upcoming Events', '${events.length}',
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
                            Text('Recent Applications',
                                style: AppTextStyles.h3),
                            const SizedBox(height: 12),
                            if (applications.isEmpty)
                              Text('No applications yet.',
                                  style: AppTextStyles.body)
                            else
                              ...applications.take(5).map((a) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: GlassCard(
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(a.fullName,
                                                    style: AppTextStyles
                                                        .bodyStrong),
                                                Text('${a.branch} • ${a.year}',
                                                    style:
                                                        AppTextStyles.caption),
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
                    );
                  },
                );
              },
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
