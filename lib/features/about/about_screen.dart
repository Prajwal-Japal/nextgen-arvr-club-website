import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/gradient_button.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/member_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late Future<List<Member>> _membersFuture;

  @override
  void initState() {
    super.initState();
    _membersFuture = DataService.getMembers();
  }

  static const _timeline = [
    [
      '2022',
      'Club Genesis',
      'Founded by passionate student developers with 2 headsets in a small lab corner.'
    ],
    [
      '2023',
      'Spatial Lab Inauguration',
      'Formally recognized as the official university XR & Gaming research body.'
    ],
    [
      '2024',
      'National Hackathon Champions',
      'Won 1st prize for an immersive disaster-simulation WebXR project.'
    ],
    [
      '2025',
      'Grant & Esports Arena',
      'Awarded a hardware grant and launched a collegiate esports tournament franchise.'
    ],
    [
      '2026',
      'Next-Gen Spatial Hub',
      'Expanding into spatial UI, 3D Gaussian splatting, and inter-collegiate championships.'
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
                  const SectionBadge(
                      label: 'Behind NextGen AR/VR', color: AppColors.purple),
                  const SizedBox(height: 16),
                  Text('Engineering the Future of Spatial Reality',
                      textAlign: TextAlign.center, style: AppTextStyles.h1),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Text(
                      'We are an ambitious community of student researchers, game developers, '
                      '3D worldbuilders, and esports competitors united by our fascination with immersive technology.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 40),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      SizedBox(
                        width: isMobile ? double.infinity : 380,
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Our Mission', style: AppTextStyles.h3),
                              const SizedBox(height: 8),
                              Text(
                                'Democratize access to next-generation spatial computing hardware '
                                'and empower every student with the technical mastery to build real VR/AR and gaming software.',
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 380,
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Our Vision', style: AppTextStyles.h3),
                              const SizedBox(height: 8),
                              Text(
                                'Establish our university as a premier incubator for immersive technologies, '
                                'producing industry-ready XR engineers, indie game creators, and top esports talent.',
                                style: AppTextStyles.body,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 56),
                  const SectionBadge(label: 'Core Leadership'),
                  const SizedBox(height: 16),
                  Text('Meet the Executive Board', style: AppTextStyles.h1),
                  const SizedBox(height: 8),
                  Text(
                    'Student leaders guiding our technical wings and running operations.',
                    style: AppTextStyles.body,
                  ),
                  const SizedBox(height: 32),
                  FutureBuilder<List<Member>>(
                    future: _membersFuture,
                    builder: (context, snapshot) {
                      final members = (snapshot.data ?? [])
                          .where((m) => m.rank == 'core' || m.rank == 'faculty')
                          .toList();
                      if (members.isEmpty) {
                        return Text(
                          'Executive board members will appear here once added from the admin panel.',
                          style: AppTextStyles.body,
                        );
                      }
                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        alignment: WrapAlignment.center,
                        children: members
                            .map((m) => SizedBox(
                                  width: isMobile ? double.infinity : 260,
                                  child: GlassCard(
                                    child: Column(
                                      children: [
                                        CircleAvatar(
                                          radius: 34,
                                          backgroundColor: AppColors.surfaceAlt,
                                          backgroundImage: m.photoUrl.isNotEmpty
                                              ? NetworkImage(m.photoUrl)
                                              : null,
                                          child: m.photoUrl.isEmpty
                                              ? Text(m.name.isNotEmpty
                                                  ? m.name[0]
                                                  : '?')
                                              : null,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(m.name,
                                            style: AppTextStyles.bodyStrong),
                                        Text(m.role,
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                    color: AppColors.cyan)),
                                        const SizedBox(height: 8),
                                        Text(m.bio,
                                            textAlign: TextAlign.center,
                                            style: AppTextStyles.body),
                                      ],
                                    ),
                                  ),
                                ))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 56),
                  const SectionBadge(
                      label: 'Milestones', color: AppColors.green),
                  const SizedBox(height: 16),
                  Text('Our Growth Timeline', style: AppTextStyles.h1),
                  const SizedBox(height: 32),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      children: _timeline
                          .map((t) => Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: GlassCard(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: AppColors.green
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(t[0],
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                    color: AppColors.green)),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(t[1], style: AppTextStyles.h3),
                                            const SizedBox(height: 4),
                                            Text(t[2],
                                                style: AppTextStyles.body),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 40),
                  GradientButton(
                    label: 'Apply for Club Membership',
                    icon: Icons.arrow_forward,
                    onPressed: () => context.go('/join'),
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
