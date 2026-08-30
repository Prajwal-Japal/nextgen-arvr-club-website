import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../services/admin_auth_service.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AdminAuthService.login(
          username: _username.text.trim(), password: _password.text);
      if (mounted) context.go('/admin/dashboard');
    } catch (e) {
      setState(() => _error = 'Invalid admin credentials. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppNavbar(),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: GlassCard(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientPrimary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child:
                        const Icon(Icons.shield, color: Colors.white, size: 26),
                  ),
                  const SizedBox(height: 18),
                  Text('Admin Gateway',
                      style: AppTextStyles.h1.copyWith(fontSize: 26)),
                  const SizedBox(height: 6),
                  Text('Shared login for NextGen AR/VR core team members.',
                      style: AppTextStyles.body, textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  Align(
                    alignment: Alignment.centerLeft,
                    child:
                        Text('Admin Username', style: AppTextStyles.bodyStrong),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _username,
                    decoration: const InputDecoration(
                      hintText: 'admin@nextgenarvr.club',
                      prefixIcon:
                          Icon(Icons.mail_outline, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Security Password',
                        style: AppTextStyles.bodyStrong),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _password,
                    obscureText: _obscure,
                    onSubmitted: (_) => _login(),
                    decoration: InputDecoration(
                      hintText: '••••••••••',
                      prefixIcon: const Icon(Icons.lock_outline,
                          color: AppColors.textMuted),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscure ? Icons.visibility : Icons.visibility_off,
                            color: AppColors.textMuted),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(_error!,
                        style: const TextStyle(
                            color: AppColors.red, fontSize: 13)),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: Center(
                      child: GradientButton(
                        label: _loading
                            ? 'Authenticating...'
                            : 'Authenticate Session',
                        icon: Icons.key,
                        loading: _loading,
                        onPressed: _login,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
