import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/event_model.dart';
import '../../models/feedback_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  ClubEvent? _selectedEvent;
  late Future<List<ClubEvent>> _eventsFuture;
  int _content = 5;
  int _organization = 5;
  int _mentor = 5;
  final _enjoyed = TextEditingController();
  final _improve = TextEditingController();
  final _topics = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _anonymous = false;
  bool _submitting = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _eventsFuture = DataService.getEvents();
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
                  const SectionBadge(label: 'Community Voice'),
                  const SizedBox(height: 16),
                  Text('Event & Session Feedback',
                      style: AppTextStyles.h1, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Your honest ratings and critiques directly shape upcoming workshops, '
                      'hackathon problem statements, and speaker sessions.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: _submitted ? _successCard() : _form(isMobile),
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

  Widget _successCard() => GlassCard(
        highlightColor: AppColors.green.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(Icons.check_circle, color: AppColors.green, size: 42),
            const SizedBox(height: 14),
            Text('Thanks for the feedback!', style: AppTextStyles.h3),
            const SizedBox(height: 8),
            Text('It helps us plan better sessions.',
                style: AppTextStyles.body),
          ],
        ),
      );

  Widget _form(bool isMobile) {
    return GlassCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Event or Session', style: AppTextStyles.bodyStrong),
          const SizedBox(height: 8),
          FutureBuilder<List<ClubEvent>>(
            future: _eventsFuture,
            builder: (context, snapshot) {
              // Only events where the admin hasn't locked feedback show up here.
              final events = (snapshot.data ?? [])
                  .where((e) => !e.feedbackLocked)
                  .toList();
              return DropdownButtonFormField<ClubEvent>(
                initialValue: _selectedEvent,
                dropdownColor: AppColors.surfaceAlt,
                style: const TextStyle(color: AppColors.textPrimary),
                hint: Text(
                  events.isEmpty
                      ? 'No sessions currently open for feedback'
                      : 'Choose a session',
                  style: const TextStyle(color: AppColors.textMuted),
                ),
                items: events
                    .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.title)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedEvent = v),
              );
            },
          ),
          const SizedBox(height: 28),
          Text('Session Ratings', style: AppTextStyles.h3),
          const Divider(height: 28, color: AppColors.border),
          _starRow('Workshop / Hackathon Content & Technical Rigor', _content,
              (v) => setState(() => _content = v)),
          const SizedBox(height: 18),
          _starRow('Event Organization, Venue, & Time Management',
              _organization, (v) => setState(() => _organization = v)),
          const SizedBox(height: 18),
          _starRow('Mentor / Speaker Guidance & Clarity', _mentor,
              (v) => setState(() => _mentor = v)),
          const SizedBox(height: 28),
          Text('Qualitative Insights', style: AppTextStyles.h3),
          const Divider(height: 28, color: AppColors.border),
          _textArea(_enjoyed, 'What did you enjoy most about this session?'),
          const SizedBox(height: 16),
          _textArea(_improve, 'What could we improve for next time?'),
          const SizedBox(height: 16),
          _textArea(_topics, 'Any additional topics you want us to cover?'),
          const SizedBox(height: 20),
          CheckboxListTile(
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v ?? false),
            title: const Text('Submit anonymously',
                style: TextStyle(color: AppColors.textPrimary)),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          if (!_anonymous)
            _row(isMobile, [
              _shortField(_name, 'Your Name (Optional)', 'e.g. Sneha Roy'),
              _shortField(
                  _email, 'Your Email (Optional)', 'sneha.roy@college.edu'),
            ]),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: GradientButton(
              label: _submitting ? 'Submitting...' : 'Submit Feedback',
              loading: _submitting,
              onPressed: _selectedEvent == null ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(bool isMobile, List<Widget> children) {
    if (isMobile) {
      return Column(children: [
        for (final c in children)
          Padding(padding: const EdgeInsets.only(top: 16), child: c)
      ]);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(children: [
        Expanded(child: children[0]),
        const SizedBox(width: 16),
        Expanded(child: children[1]),
      ]),
    );
  }

  Widget _shortField(TextEditingController c, String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 8),
        TextField(controller: c, decoration: InputDecoration(hintText: hint)),
      ],
    );
  }

  Widget _textArea(TextEditingController c, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 8),
        TextField(
            controller: c,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'Type here...')),
      ],
    );
  }

  Widget _starRow(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.bodyStrong)),
            Text('$value / 5 Stars',
                style: AppTextStyles.caption.copyWith(color: AppColors.amber)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (i) {
            final filled = i < value;
            return IconButton(
              onPressed: () => onChanged(i + 1),
              icon: Icon(filled ? Icons.star : Icons.star_border,
                  color: AppColors.amber),
            );
          }),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      await DataService.submitFeedback(SessionFeedback(
        id: '',
        eventId: _selectedEvent!.id,
        eventName: _selectedEvent!.title,
        contentRating: _content,
        organizationRating: _organization,
        mentorRating: _mentor,
        enjoyed: _enjoyed.text.trim(),
        improvements: _improve.text.trim(),
        topicRequests: _topics.text.trim(),
        anonymous: _anonymous,
        name: _name.text.trim(),
        email: _email.text.trim(),
      ));
      setState(() {
        _submitted = true;
        _submitting = false;
      });
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}
