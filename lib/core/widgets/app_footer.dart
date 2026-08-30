import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../../utils/responsive.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    Widget column(String title, List<Widget> children) {
      return SizedBox(
        width: isMobile ? double.infinity : 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.h3),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      );
    }

    Widget link(String label, {VoidCallback? onTap}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: onTap,
            child: Text(label, style: AppTextStyles.body),
          ),
        );

    return Container(
      width: double.infinity,
      padding:
          EdgeInsets.symmetric(horizontal: isMobile ? 16 : 48, vertical: 48),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 40,
            runSpacing: 32,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 280,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16),
                        children: [
                          const TextSpan(
                              text: 'NEXTGEN ',
                              style: TextStyle(color: AppColors.textPrimary)),
                          TextSpan(
                              text: 'AR/VR',
                              style: TextStyle(color: AppColors.cyan)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pioneering immersive computing, WebXR, game engineering, '
                      'and collegiate competitive e-sports at our campus spatial lab.',
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              column('Club Portals', [
                link('About Us & Team', onTap: () => context.go('/about')),
                link('Events', onTap: () => context.go('/events')),
                link('Members Directory', onTap: () => context.go('/members')),
                link('Join the Club', onTap: () => context.go('/join')),
                link('E-Sports Hub', onTap: () => context.go('/esports')),
              ]),
              column('Community & Support', [
                link('Session Feedback', onTap: () => context.go('/feedback')),
                link('Contact Lab Team', onTap: () => context.go('/contact')),
                link('Admin Access', onTap: () => context.go('/admin/login')),
              ]),
              column('Spatial Lab', [
                Text(AppConstants.labLocation, style: AppTextStyles.body),
                const SizedBox(height: 8),
                Text(AppConstants.contactEmail, style: AppTextStyles.body),
              ]),
            ],
          ),
          const SizedBox(height: 32),
          Divider(color: AppColors.border),
          const SizedBox(height: 16),
          Text(
            '© ${DateTime.now().year} ${AppConstants.clubName} Tech Club. Built with Flutter.',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
