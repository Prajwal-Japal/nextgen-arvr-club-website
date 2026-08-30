import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/registration_model.dart';
import '../../services/admin_auth_service.dart';
import '../../services/data_service.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _resetting = false;
  String? _resetMessage;
  bool _resetError = false;

  final _historyEmail = TextEditingController();
  final _historyRoll = TextEditingController();
  List<Registration>? _historyResults;
  bool _searching = false;

  Future<void> _resetPassword() async {
    if (_newPassword.text.length < 6) {
      setState(() {
        _resetError = true;
        _resetMessage = 'Password must be at least 6 characters.';
      });
      return;
    }
    if (_newPassword.text != _confirmPassword.text) {
      setState(() {
        _resetError = true;
        _resetMessage = 'Passwords do not match.';
      });
      return;
    }
    setState(() {
      _resetting = true;
      _resetMessage = null;
    });
    try {
      await AdminAuthService.resetPassword(_newPassword.text);
      _newPassword.clear();
      _confirmPassword.clear();
      setState(() {
        _resetError = false;
        _resetMessage =
            'Password updated. Share the new password with the rest of the core team.';
      });
    } catch (e) {
      setState(() {
        _resetError = true;
        _resetMessage = 'Could not update password: $e';
      });
    } finally {
      setState(() => _resetting = false);
    }
  }

  Future<void> _searchHistory() async {
    if (_historyEmail.text.trim().isEmpty || _historyRoll.text.trim().isEmpty)
      return;
    setState(() => _searching = true);
    final results = await DataService.historyFor(
      email: _historyEmail.text.trim(),
      rollNumber: _historyRoll.text.trim(),
    );
    setState(() {
      _historyResults = results;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Admin Settings', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text('Shared admin password and member participation history.',
            style: AppTextStyles.body),
        const SizedBox(height: 24),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Reset Shared Admin Password', style: AppTextStyles.h3),
              const SizedBox(height: 6),
              Text(
                'This changes the password every admin uses to log in. '
                'Make sure to share the new password with the rest of the core team afterward.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _newPassword,
                      obscureText: true,
                      decoration:
                          const InputDecoration(labelText: 'New password'),
                    ),
                  ),
                  SizedBox(
                    width: 280,
                    child: TextField(
                      controller: _confirmPassword,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Confirm new password'),
                    ),
                  ),
                ],
              ),
              if (_resetMessage != null) ...[
                const SizedBox(height: 12),
                Text(_resetMessage!,
                    style: TextStyle(
                        color: _resetError ? AppColors.red : AppColors.green,
                        fontSize: 13)),
              ],
              const SizedBox(height: 16),
              GradientButton(
                label: _resetting ? 'Updating...' : 'Update Password',
                icon: Icons.lock_reset,
                loading: _resetting,
                onPressed: _resetPassword,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Event & Volunteering History Lookup',
                  style: AppTextStyles.h3),
              const SizedBox(height: 6),
              Text(
                'Find every event a specific person registered for or volunteered at, '
                'by their email and roll number.',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: 260,
                    child: TextField(
                      controller: _historyEmail,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _historyRoll,
                      decoration:
                          const InputDecoration(labelText: 'Roll number'),
                    ),
                  ),
                  GradientButton(
                    label: _searching ? 'Searching...' : 'Search',
                    icon: Icons.search,
                    loading: _searching,
                    onPressed: _searchHistory,
                  ),
                ],
              ),
              if (_historyResults != null) ...[
                const SizedBox(height: 20),
                if (_historyResults!.isEmpty)
                  Text(
                      'No registrations or volunteering entries found for those details.',
                      style: AppTextStyles.body)
                else
                  ..._historyResults!.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              r.formType == 'volunteering'
                                  ? Icons.volunteer_activism
                                  : Icons.how_to_reg,
                              size: 16,
                              color: r.formType == 'volunteering'
                                  ? AppColors.purple
                                  : AppColors.cyan,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${r.formType == 'volunteering' ? 'Volunteered' : 'Registered'} • Event ID ${r.eventId}'
                                '${r.submittedAt != null ? ' • ${DateFormat('MMM d, yyyy').format(r.submittedAt!)}' : ''}',
                                style: AppTextStyles.body,
                              ),
                            ),
                          ],
                        ),
                      )),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
