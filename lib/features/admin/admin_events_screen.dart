import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/event_model.dart';
import '../../services/data_service.dart';

class AdminEventsScreen extends StatefulWidget {
  const AdminEventsScreen({super.key});

  @override
  State<AdminEventsScreen> createState() => _AdminEventsScreenState();
}

class _AdminEventsScreenState extends State<AdminEventsScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _location = TextEditingController();
  final _totalSpots = TextEditingController(text: '0');
  String _type = 'workshop';
  DateTime _date = DateTime.now().add(const Duration(days: 7));
  bool _saving = false;
  late Future<List<ClubEvent>> _eventsFuture;

  @override
  void initState() {
    super.initState();
    _eventsFuture = DataService.getEvents();
  }

  void _reload() => setState(() => _eventsFuture = DataService.getEvents());

  Future<void> _create() async {
    if (_title.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await DataService.createEvent(ClubEvent(
      id: '',
      title: _title.text.trim(),
      type: _type,
      description: _description.text.trim(),
      date: _date,
      location: _location.text.trim(),
      totalSpots: int.tryParse(_totalSpots.text.trim()) ?? 0,
    ));
    _title.clear();
    _description.clear();
    _location.clear();
    _totalSpots.text = '0';
    setState(() => _saving = false);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Events & Registrants', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text(
          'Publish events, lock/unlock registration, volunteering, or feedback per event, '
          'and design each event\'s custom sign-up form.',
          style: AppTextStyles.body,
        ),
        const SizedBox(height: 20),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Create Event', style: AppTextStyles.h3),
              const SizedBox(height: 16),
              TextField(
                  controller: _title,
                  decoration: const InputDecoration(labelText: 'Event title')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                dropdownColor: AppColors.surfaceAlt,
                items: const [
                  DropdownMenuItem(value: 'workshop', child: Text('Workshop')),
                  DropdownMenuItem(
                      value: 'hackathon', child: Text('Hackathon')),
                  DropdownMenuItem(value: 'esports', child: Text('E-Sports')),
                ],
                onChanged: (v) => setState(() => _type = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 12),
              TextField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Location')),
              const SizedBox(height: 12),
              TextField(
                controller: _totalSpots,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Total spots (0 = unlimited)'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Date: ${DateFormat('MMM d, yyyy').format(_date)}',
                      style: AppTextStyles.body),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                    child: const Text('Change'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GradientButton(
                  label: _saving ? 'Saving...' : 'Publish Event',
                  loading: _saving,
                  onPressed: _create),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: Text('Published Events', style: AppTextStyles.h3)),
            IconButton(
              tooltip: 'Refresh',
              onPressed: _reload,
              icon: const Icon(Icons.refresh,
                  size: 20, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<ClubEvent>>(
          future: _eventsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load events:\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(color: AppColors.red));
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final events = snapshot.data!;
            if (events.isEmpty)
              return Text('No events yet.', style: AppTextStyles.body);
            return Column(
              children: events
                  .map((e) => _EventAdminCard(event: e, onChanged: _reload))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _EventAdminCard extends StatefulWidget {
  final ClubEvent event;
  final VoidCallback onChanged;
  const _EventAdminCard({required this.event, required this.onChanged});

  @override
  State<_EventAdminCard> createState() => _EventAdminCardState();
}

class _EventAdminCardState extends State<_EventAdminCard> {
  late bool _regLocked = widget.event.registrationLocked;
  late bool _volLocked = widget.event.volunteeringLocked;
  late bool _fbLocked = widget.event.feedbackLocked;

  Future<void> _toggle(
      String field, bool locked, void Function(bool) apply) async {
    setState(() => apply(locked));
    await DataService.updateEvent(widget.event.id, {field: locked});
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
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
                      Text(event.title, style: AppTextStyles.bodyStrong),
                      Text(
                          '${event.type} • ${DateFormat('MMM d, yyyy').format(event.date)}',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.red),
                  onPressed: () async {
                    await DataService.deleteEvent(event.id);
                    widget.onChanged();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 8,
              children: [
                _lockSwitch(
                    'Registration',
                    _regLocked,
                    (v) => _toggle('registration_locked', v,
                        (locked) => _regLocked = locked)),
                _lockSwitch(
                    'Volunteering',
                    _volLocked,
                    (v) => _toggle('volunteering_locked', v,
                        (locked) => _volLocked = locked)),
                _lockSwitch(
                    'Feedback',
                    _fbLocked,
                    (v) => _toggle(
                        'feedback_locked', v, (locked) => _fbLocked = locked)),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _navButton(context, 'Registration Form', Icons.edit_note,
                    '/admin/events/${event.id}/form/registration'),
                _navButton(context, 'Volunteering Form', Icons.edit_note,
                    '/admin/events/${event.id}/form/volunteering'),
                _navButton(context, 'View Registrations', Icons.list_alt,
                    '/admin/events/${event.id}/registrations/registration'),
                _navButton(context, 'View Volunteers', Icons.list_alt,
                    '/admin/events/${event.id}/registrations/volunteering'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _lockSwitch(String label, bool locked, ValueChanged<bool> onToggle) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ${locked ? 'locked' : 'open'}',
            style: AppTextStyles.caption),
        Switch(
          value: !locked, // switch ON means "open"
          onChanged: (open) => onToggle(!open),
          activeThumbColor: AppColors.green,
        ),
      ],
    );
  }

  Widget _navButton(
      BuildContext context, String label, IconData icon, String path) {
    return OutlinedButton.icon(
      onPressed: () => context.go(path),
      icon: Icon(icon, size: 15, color: AppColors.cyan),
      label: Text(label,
          style: const TextStyle(color: AppColors.cyan, fontSize: 12.5)),
      style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.border)),
    );
  }
}
