import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/event_model.dart';
import '../../models/form_field_def_model.dart';
import '../../models/registration_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

/// The public registration/volunteering form for one event. Which
/// extra fields appear here is entirely controlled by the admin's
/// form builder for this event + form type - this screen just
/// renders whatever it finds, plus the three fields every submission
/// always needs (name, email, roll number) for the duplicate check.
class EventRegistrationScreen extends StatefulWidget {
  final String eventId;
  final String formType; // 'registration' | 'volunteering'

  const EventRegistrationScreen(
      {super.key, required this.eventId, required this.formType});

  @override
  State<EventRegistrationScreen> createState() =>
      _EventRegistrationScreenState();
}

class _EventRegistrationScreenState extends State<EventRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _roll = TextEditingController();
  final Map<String, TextEditingController> _textControllers = {};
  final Map<String, String?> _dropdownValues = {};
  final Map<String, bool> _checkboxValues = {};

  bool _submitting = false;
  bool _submitted = false;
  bool _duplicateError = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _roll.dispose();
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String get _title => widget.formType == 'volunteering'
      ? 'Volunteer Sign-Up'
      : 'Event Registration';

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
              child: FutureBuilder(
                future: Future.wait([
                  DataService.eventsStream().first,
                  DataService.formFieldsOnce(widget.eventId, widget.formType),
                ]),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final events = snapshot.data![0] as List<ClubEvent>;
                  final fields = snapshot.data![1] as List<FormFieldDef>;
                  final matches = events.where((e) => e.id == widget.eventId);
                  final event = matches.isEmpty ? null : matches.first;

                  if (event == null) {
                    return Text('Event not found.', style: AppTextStyles.body);
                  }

                  final locked = widget.formType == 'volunteering'
                      ? event.volunteeringLocked
                      : event.registrationLocked;

                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      children: [
                        const SectionBadge(label: 'Sign Up'),
                        const SizedBox(height: 16),
                        Text(_title,
                            style: AppTextStyles.h1,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text(event.title,
                            style: AppTextStyles.body,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 32),
                        if (locked)
                          _lockedCard()
                        else if (_submitted)
                          _successCard()
                        else if (_duplicateError)
                          _duplicateCard()
                        else
                          _form(isMobile, fields),
                      ],
                    ),
                  );
                },
              ),
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  Widget _lockedCard() => GlassCard(
        highlightColor: AppColors.amber.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.lock_outline, color: AppColors.amber, size: 36),
            const SizedBox(height: 12),
            Text(
              widget.formType == 'volunteering'
                  ? 'Volunteering sign-ups are currently closed for this event.'
                  : 'Registration is currently closed for this event.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  Widget _successCard() => GlassCard(
        highlightColor: AppColors.green.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.check_circle, color: AppColors.green, size: 40),
            const SizedBox(height: 12),
            Text('You\'re in!', style: AppTextStyles.h3),
            const SizedBox(height: 6),
            Text('Your submission has been recorded.',
                style: AppTextStyles.body),
          ],
        ),
      );

  Widget _duplicateCard() => GlassCard(
        highlightColor: AppColors.red.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.info_outline, color: AppColors.red, size: 36),
            const SizedBox(height: 12),
            Text('Already submitted', style: AppTextStyles.h3),
            const SizedBox(height: 6),
            Text(
              'A submission with this email and roll number already exists for this event.',
              style: AppTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  Widget _form(bool isMobile, List<FormFieldDef> fields) {
    return Form(
      key: _formKey,
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field(_name, 'Full Name', required: true),
            const SizedBox(height: 16),
            _field(_email, 'Email Address',
                required: true, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            _field(_roll, 'Roll Number', required: true),
            if (fields.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Divider(color: AppColors.border),
              const SizedBox(height: 16),
            ],
            ...fields.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _customField(f),
                )),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GradientButton(
                label: _submitting ? 'Submitting...' : 'Submit',
                icon: Icons.send,
                loading: _submitting,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {bool required = false,
      TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(style: AppTextStyles.bodyStrong, children: [
            TextSpan(text: label),
            if (required)
              const TextSpan(
                  text: ' *', style: TextStyle(color: AppColors.cyan)),
          ]),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          keyboardType: keyboardType,
          decoration: const InputDecoration(hintText: ''),
          validator: (v) =>
              required && (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _customField(FormFieldDef f) {
    switch (f.fieldType) {
      case 'dropdown':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(f),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _dropdownValues[f.id],
              dropdownColor: AppColors.surfaceAlt,
              style: const TextStyle(color: AppColors.textPrimary),
              items: f.options
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: (v) => setState(() => _dropdownValues[f.id] = v),
              validator: (v) => f.required && v == null ? 'Required' : null,
            ),
          ],
        );
      case 'checkbox':
        return CheckboxListTile(
          value: _checkboxValues[f.id] ?? false,
          onChanged: (v) => setState(() => _checkboxValues[f.id] = v ?? false),
          title: Text(f.label,
              style: const TextStyle(color: AppColors.textPrimary)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        );
      case 'number':
        final c =
            _textControllers.putIfAbsent(f.id, () => TextEditingController());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(f),
            const SizedBox(height: 8),
            TextFormField(
              controller: c,
              keyboardType: TextInputType.number,
              validator: (v) => f.required && (v == null || v.trim().isEmpty)
                  ? 'Required'
                  : null,
            ),
          ],
        );
      default: // text
        final c =
            _textControllers.putIfAbsent(f.id, () => TextEditingController());
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label(f),
            const SizedBox(height: 8),
            TextFormField(
              controller: c,
              validator: (v) => f.required && (v == null || v.trim().isEmpty)
                  ? 'Required'
                  : null,
            ),
          ],
        );
    }
  }

  Widget _label(FormFieldDef f) => RichText(
        text: TextSpan(style: AppTextStyles.bodyStrong, children: [
          TextSpan(text: f.label),
          if (f.required)
            const TextSpan(text: ' *', style: TextStyle(color: AppColors.cyan)),
        ]),
      );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _duplicateError = false;
    });

    final fields =
        await DataService.formFieldsOnce(widget.eventId, widget.formType);
    final responses = <String, dynamic>{};
    for (final f in fields) {
      switch (f.fieldType) {
        case 'dropdown':
          responses[f.label] = _dropdownValues[f.id] ?? '';
          break;
        case 'checkbox':
          responses[f.label] = _checkboxValues[f.id] ?? false;
          break;
        default:
          responses[f.label] = _textControllers[f.id]?.text.trim() ?? '';
      }
    }

    try {
      await DataService.submitRegistration(Registration(
        id: '',
        eventId: widget.eventId,
        formType: widget.formType,
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        rollNumber: _roll.text.trim(),
        responses: responses,
      ));
      setState(() {
        _submitted = true;
        _submitting = false;
      });
    } on DuplicateSubmissionException {
      setState(() {
        _duplicateError = true;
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
