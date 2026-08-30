import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  String _subject = 'General Club Inquiry';
  bool _submitting = false;
  bool _submitted = false;

  static const _subjects = [
    'General Club Inquiry',
    'Sponsorship',
    'E-Sports Scrims',
    'Media / Press',
    'Other',
  ];

  static const _faqs = [
    [
      'Do I need prior VR headset ownership or coding experience to join?',
      'Not at all! We provide dedicated headsets in our physical lab and pair beginners with senior leads.'
    ],
    [
      'Are workshops, hackathons, and tournaments free?',
      'Yes, all official club events are free for members.'
    ],
    [
      'Can students from non-CS branches apply?',
      'Absolutely — ECE, Mechanical, Design, and any other branch is welcome.'
    ],
    [
      'How does the E-Sports leaderboard scoring work?',
      'Points combine match placement and elimination kills, shown live on the E-Sports Hub.'
    ],
    [
      'How can our company or studio sponsor a hackathon prize pool?',
      'Reach out through this contact form with the "Sponsorship" subject and the core team will follow up.'
    ],
  ];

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
                  const SectionBadge(label: 'Connect With NextGen'),
                  const SizedBox(height: 16),
                  Text('Get in Touch', style: AppTextStyles.h1),
                  const SizedBox(height: 10),
                  Text(
                      'Have questions about recruitment or sponsorship? Reach out directly.',
                      style: AppTextStyles.body,
                      textAlign: TextAlign.center),
                  const SizedBox(height: 36),
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    children: [
                      SizedBox(
                        width: isMobile ? double.infinity : 340,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Spatial Computing Lab & HQ',
                                style: AppTextStyles.h3),
                            const SizedBox(height: 12),
                            _infoTile(
                                Icons.location_on,
                                'Physical Lab Location',
                                AppConstants.labLocation),
                            const SizedBox(height: 12),
                            _infoTile(Icons.email, 'Official Inquiries Email',
                                AppConstants.contactEmail),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 380,
                        child: _submitted ? _successCard() : _form(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 56),
                  const SectionBadge(label: 'FAQ', color: AppColors.green),
                  const SizedBox(height: 16),
                  Text('Frequently Asked Questions', style: AppTextStyles.h1),
                  const SizedBox(height: 24),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 700),
                    child: Column(
                      children: _faqs
                          .map((f) => Theme(
                                data: Theme.of(context)
                                    .copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  title: Text(f[0],
                                      style: AppTextStyles.bodyStrong
                                          .copyWith(color: AppColors.cyan)),
                                  collapsedBackgroundColor: AppColors.surface,
                                  backgroundColor: AppColors.surface,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          16, 0, 16, 16),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(f[1],
                                            style: AppTextStyles.body),
                                      ),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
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

  Widget _infoTile(IconData icon, String title, String subtitle) {
    return GlassCard(
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyStrong),
                Text(subtitle, style: AppTextStyles.body),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _successCard() => GlassCard(
        highlightColor: AppColors.green.withValues(alpha: 0.4),
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.check_circle, color: AppColors.green, size: 36),
            const SizedBox(height: 12),
            Text('Message sent!', style: AppTextStyles.h3),
            const SizedBox(height: 6),
            Text("We'll get back to you soon.", style: AppTextStyles.body),
          ],
        ),
      );

  Widget _form() {
    return Form(
      key: _formKey,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Send Direct Message', style: AppTextStyles.h3),
            const SizedBox(height: 16),
            _field(_name, 'Your Name', 'e.g. Samar Singh', required: true),
            const SizedBox(height: 14),
            _field(_email, 'Email Address', 'e.g. samar@college.edu',
                required: true, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 14),
            Text('Subject', style: AppTextStyles.bodyStrong),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _subject,
              dropdownColor: AppColors.surfaceAlt,
              style: const TextStyle(color: AppColors.textPrimary),
              items: _subjects
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _subject = v!),
            ),
            const SizedBox(height: 14),
            _field(_message, 'Your Message', 'Type your message here...',
                required: true, maxLines: 4),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: Center(
                child: GradientButton(
                  label: _submitting ? 'Sending...' : 'Send Message',
                  loading: _submitting,
                  onPressed: _submit,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, String hint,
      {bool required = false,
      int maxLines = 1,
      TextInputType keyboardType = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          maxLines: maxLines,
          keyboardType: keyboardType,
          decoration: InputDecoration(hintText: hint),
          validator: (v) =>
              required && (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      await DataService.submitContactMessage(
        name: _name.text.trim(),
        email: _email.text.trim(),
        subject: _subject,
        message: _message.text.trim(),
      );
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
