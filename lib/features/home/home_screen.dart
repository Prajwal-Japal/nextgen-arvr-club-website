import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../utils/responsive.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _stats = [
    ['250+', 'ACTIVE BUILDERS'],
    ['24+', 'XR & GAME PROJECTS'],
    ['50+', 'WORKSHOPS & JAMS'],
    ['\$15,000+', 'ESPORTS POOL WON'],
  ];

  static const _wings = [
    [
      'AR/VR & Spatial Computing',
      'WebXR apps, Meta Quest 3 hand-tracking, and spatial UI experiments.'
    ],
    [
      'Next-Gen Game Development',
      'Photorealistic environments and multiplayer architectures in Unreal & Unity.'
    ],
    [
      'AI & Spatial Intelligence',
      'Gaussian splatting, NeRFs, and real-time computer vision in VR.'
    ],
    [
      '3D Art & Virtual Worldbuilding',
      'Cybernetic avatars, sci-fi environments, and spatial UI/UX design.'
    ],
    [
      'E-Sports Competitive Division',
      'Inter-collegiate LAN championships and tournament leaderboards.'
    ],
    [
      'Immersive Tech Research',
      'Undergraduate research on haptics, motion capture, and telepresence.'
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
                  horizontal: isMobile ? 20 : 60, vertical: 70),
              child: Column(
                children: [
                  const SectionBadge(
                      label: 'Next-Gen Spatial Computing & Esports Lab'),
                  const SizedBox(height: 20),
                  Text(
                    'Immerse. Innovate.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.display
                        .copyWith(fontSize: isMobile ? 32 : 48),
                  ),
                  ShaderMask(
                    shaderCallback: (rect) =>
                        AppColors.gradientPrimary.createShader(rect),
                    child: Text(
                      'Shape Virtual Worlds.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.display.copyWith(
                        fontSize: isMobile ? 32 : 48,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Text(
                      'We are the premier collegiate tech club pushing the frontiers of '
                      'Extended Reality (XR), Game Engineering, Spatial AI, and Competitive E-Sports.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      GradientButton(
                        label: 'Join Club for Fall \'26',
                        icon: Icons.arrow_forward,
                        onPressed: () => context.go('/join'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go('/events'),
                        icon: const Icon(Icons.event,
                            size: 16, color: AppColors.textPrimary),
                        label: const Text('Explore Events',
                            style: TextStyle(color: AppColors.textPrimary)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                        ),
                      ),
                      GradientButton(
                        label: 'E-Sports Hub',
                        icon: Icons.videogame_asset,
                        gradient: AppColors.gradientEsports,
                        onPressed: () => context.go('/esports'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 46),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: _stats
                        .map((s) => SizedBox(
                              width: isMobile ? double.infinity : 190,
                              child: GlassCard(
                                child: Column(
                                  children: [
                                    Text(s[0], style: AppTextStyles.h1),
                                    const SizedBox(height: 6),
                                    Text(s[1], style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 60, vertical: 60),
              color: AppColors.surface,
              child: Column(
                children: [
                  const SectionBadge(
                      label: 'Wings & Domains',
                      icon: Icons.hub,
                      color: AppColors.purple),
                  const SizedBox(height: 16),
                  Text('Explore Our Technical Wings', style: AppTextStyles.h1),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Every member chooses their primary specialization domain while '
                      'collaborating on multi-disciplinary capstone projects.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: _wings
                        .map((w) => SizedBox(
                              width: isMobile ? double.infinity : 340,
                              child: GlassCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        gradient: AppColors.gradientPrimary,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.view_in_ar,
                                          color: Colors.white, size: 20),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(w[0], style: AppTextStyles.h3),
                                    const SizedBox(height: 8),
                                    Text(w[1], style: AppTextStyles.body),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 20 : 60, vertical: 60),
              child: GlassCard(
                highlightColor: AppColors.purple.withValues(alpha: 0.4),
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Text('Build the Metaverse With Us.',
                        style: AppTextStyles.h1, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        'No previous VR headset ownership required. If you have passion for '
                        '3D graphics, coding, game design, or competitive esports, there is a place for you.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GradientButton(
                      label: 'Submit Membership Application',
                      icon: Icons.arrow_forward,
                      onPressed: () => context.go('/join'),
                    ),
                  ],
                ),
              ),
            ),
            const AppFooter(),
          ],
        ),
      ),
    );
  }
}
