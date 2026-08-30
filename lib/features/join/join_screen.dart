import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/application_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _roll = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _motivation = TextEditingController();
  final _experience = TextEditingController();
  final _portfolio = TextEditingController();

  String _branch = 'Computer Science & Engineering';
  String _year = '1st Year (Freshman)';
  final Set<String> _domains = {};
  bool _submitting = false;
  bool _submitted = false;

  static const _branches = [
    'Computer Science & Engineering',
    'Electronics & Communication',
    'Information Technology',
    'Mechanical Engineering',
    'Artificial Intelligence & Data Science',
    'Other',
  ];

  static const _years = [
    '1st Year (Freshman)',
    '2nd Year',
    '3rd Year',
    '4th Year (Final Year)',
  ];

  static const _domainOptions = [
    'AR/VR & Spatial Computing',
    'Unreal / Game Development',
    'AI & Spatial Vision',
    '3D Art & UI/UX Design',
    'E-Sports League Operations',
  ];

  @override
  void dispose() {
    _name.dispose();
    _roll.dispose();
    _email.dispose();
    _phone.dispose();
    _motivation.dispose();
    _experience.dispose();
    _portfolio.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_domains.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select at least one domain of interest.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await DataService.submitApplication(Application(
        id: '',
        fullName: _name.text.trim(),
        rollNumber: _roll.text.trim(),
        branch: _branch,
        year: _year,
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        domains: _domains.toList(),
        motivation: _motivation.text.trim(),
        priorExperience: _experience.text.trim(),
        portfolioUrl: _portfolio.text.trim(),
      ));
      setState(() {
        _submitted = true;
        _submitting = false;
      });
    } catch (e) {
      setState(() => _submitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Something went wrong: $e')));
      }
    }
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
                  const SectionBadge(label: 'Recruitment Portal'),
                  const SizedBox(height: 16),
                  Text('Join the NextGen AR/VR Cohort',
                      style: AppTextStyles.h1, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Work on cutting-edge spatial computing projects, access dedicated VR '
                      'hardware, and represent the university in national hackathons and esports tournaments.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 36),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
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

  Widget _successCard() {
    return GlassCard(
      highlightColor: AppColors.green.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          const Icon(Icons.check_circle, color: AppColors.green, size: 42),
          const SizedBox(height: 14),
          Text('Application submitted!', style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(
            'The core team will review your application and reach out on the email or phone you provided.',
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _form(bool isMobile) {
    return Form(
      key: _formKey,
      child: GlassCard(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('1. Personal & Academic Credentials', style: AppTextStyles.h3),
            const Divider(height: 32, color: AppColors.border),
            _row(isMobile, [
              _field(_name, 'Full Name', 'e.g. Samar Singh', required: true),
              _field(_roll, 'Roll Number / Register No.', 'e.g. 24CS108',
                  required: true),
            ]),
            const SizedBox(height: 16),
            _row(isMobile, [
              _dropdown('Branch / Department', _branch, _branches,
                  (v) => setState(() => _branch = v!)),
              _dropdown('Current Academic Year', _year, _years,
                  (v) => setState(() => _year = v!)),
            ]),
            const SizedBox(height: 16),
            _row(isMobile, [
              _field(_email, 'College / Personal Email',
                  'e.g. student@college.edu',
                  required: true, keyboardType: TextInputType.emailAddress),
              _field(_phone, 'Phone / WhatsApp Number', 'e.g. +91 98765 43210',
                  required: true),
            ]),
            const SizedBox(height: 32),
            Text('2. Area(s) of Interest & Specialization',
                style: AppTextStyles.h3),
            const Divider(height: 32, color: AppColors.border),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _domainOptions.map((d) {
                final selected = _domains.contains(d);
                return SizedBox(
                  width: isMobile ? double.infinity : 330,
                  child: InkWell(
                    onTap: () => setState(() {
                      selected ? _domains.remove(d) : _domains.add(d);
                    }),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.cyan.withValues(alpha: 0.08)
                            : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color:
                                selected ? AppColors.cyan : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                              selected
                                  ? Icons.check_box
                                  : Icons.check_box_outline_blank,
                              color: selected
                                  ? AppColors.cyan
                                  : AppColors.textMuted,
                              size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                              child: Text(d, style: AppTextStyles.bodyStrong)),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            Text('3. Motivation & Experience', style: AppTextStyles.h3),
            const Divider(height: 32, color: AppColors.border),
            _field(_motivation, 'Why do you want to join NextGen AR/VR?',
                'Tell us what excites you...',
                required: true, maxLines: 4),
            const SizedBox(height: 16),
            _field(_experience, 'Prior Experience or Projects (Optional)',
                'Any previous experience with Unity, Unreal, Blender...',
                maxLines: 3),
            const SizedBox(height: 16),
            _field(_portfolio, 'Portfolio / GitHub / LinkedIn Link (Optional)',
                'https://github.com/your-username'),
            const SizedBox(height: 28),
            Align(
              alignment: Alignment.centerRight,
              child: GradientButton(
                label: _submitting ? 'Submitting...' : 'Submit Application',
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

  Widget _row(bool isMobile, List<Widget> children) {
    if (isMobile) {
      return Column(
        children: [
          for (final c in children)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: c)
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: children[0]),
        const SizedBox(width: 16),
        Expanded(child: children[1]),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String hint, {
    bool required = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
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
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(hintText: hint),
          validator: (v) {
            if (required && (v == null || v.trim().isEmpty))
              return 'This field is required';
            return null;
          },
        ),
      ],
    );
  }

  Widget _dropdown(String label, String value, List<String> options,
      ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(style: AppTextStyles.bodyStrong, children: [
            TextSpan(text: label),
            const TextSpan(text: ' *', style: TextStyle(color: AppColors.cyan)),
          ]),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          dropdownColor: AppColors.surfaceAlt,
          style: const TextStyle(color: AppColors.textPrimary),
          items: options
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
