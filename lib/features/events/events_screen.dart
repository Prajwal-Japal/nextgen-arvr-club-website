import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/event_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late Future<List<ClubEvent>> _future;

  @override
  void initState() {
    super.initState();
    _future = DataService.getEvents();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      appBar: const AppNavbar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 60, vertical: 60),
              child: Column(
                children: [
                  const SectionBadge(
                      label: 'Upcoming Spotlight', color: AppColors.amber),
                  const SizedBox(height: 16),
                  Text('Events & Hackathons', style: AppTextStyles.h1),
                  const SizedBox(height: 10),
                  Text(
                      'Workshops, jams, and championships. Tap an event to register or volunteer.',
                      style: AppTextStyles.body),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _future = DataService.getEvents()),
                    icon: const Icon(Icons.refresh,
                        size: 16, color: AppColors.textSecondary),
                    label: const Text('Refresh',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 20),
                  FutureBuilder<List<ClubEvent>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 60),
                          child: Text(
                            'Could not load events:\n${snapshot.error}',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.red),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: CircularProgressIndicator(),
                        );
                      }
                      final events = snapshot.data!;
                      if (events.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                              'No events published yet. Check back soon!',
                              style: AppTextStyles.body),
                        );
                      }
                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: events
                            .map(
                                (e) => _EventCard(event: e, isMobile: isMobile))
                            .toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final ClubEvent event;
  final bool isMobile;
  const _EventCard({required this.event, required this.isMobile});

  Color get _typeColor {
    switch (event.type) {
      case 'hackathon':
        return AppColors.purple;
      case 'esports':
        return AppColors.pink;
      default:
        return AppColors.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isMobile ? double.infinity : 340,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _typeColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(event.type.toUpperCase(),
                  style: AppTextStyles.caption.copyWith(color: _typeColor)),
            ),
            const SizedBox(height: 12),
            Text(event.title, style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 13, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    DateFormat('MMM d, yyyy • h:mm a').format(event.date),
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (event.location.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on,
                      size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                      child:
                          Text(event.location, style: AppTextStyles.caption)),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Text(event.description,
                style: AppTextStyles.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _actionButton(
                  context,
                  label: event.registrationLocked
                      ? 'Registration Closed'
                      : 'Register',
                  icon: Icons.how_to_reg,
                  locked: event.registrationLocked,
                  color: AppColors.cyan,
                  onTap: () => context.go('/events/${event.id}/register'),
                ),
                _actionButton(
                  context,
                  label: event.volunteeringLocked
                      ? 'Volunteering Closed'
                      : 'Volunteer',
                  icon: Icons.volunteer_activism,
                  locked: event.volunteeringLocked,
                  color: AppColors.purple,
                  onTap: () => context.go('/events/${event.id}/volunteer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool locked,
    required Color color,
    required VoidCallback onTap,
  }) {
    return OutlinedButton.icon(
      onPressed: locked ? null : onTap,
      icon: Icon(icon, size: 15, color: locked ? AppColors.textMuted : color),
      label: Text(label,
          style: TextStyle(
              color: locked ? AppColors.textMuted : color, fontSize: 12.5)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(
            color: locked ? AppColors.border : color.withValues(alpha: 0.5)),
      ),
    );
  }
}
