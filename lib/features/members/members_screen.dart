import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/member_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';
  String _rankFilter = 'all'; // all | core | active | alumni
  late Future<List<Member>> _future;

  @override
  void initState() {
    super.initState();
    _future = DataService.getMembers();
  }

  void _refresh() {
    setState(() => _future = DataService.getMembers());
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
                  const SectionBadge(
                      label: 'Community Directory', icon: Icons.people),
                  const SizedBox(height: 16),
                  Text('NextGen Member Records', style: AppTextStyles.h1),
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      'Discover our talented engineers, researchers, artists, and esports '
                      'champions across all departments and graduating batches.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body,
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    onChanged: (v) => setState(() => _search = v.toLowerCase()),
                    decoration: const InputDecoration(
                      hintText: 'Search member name, roll number, or role...',
                      prefixIcon:
                          Icon(Icons.search, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _filterChip('All Ranks', 'all'),
                      _filterChip('Core Leadership', 'core'),
                      _filterChip('Active Members', 'active'),
                      _filterChip('Alumni', 'alumni'),
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: _refresh,
                        icon: const Icon(Icons.refresh,
                            color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 60),
              child: FutureBuilder<List<Member>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child: Text(
                        'Could not load members:\n${snapshot.error}',
                        style:
                            AppTextStyles.body.copyWith(color: AppColors.red),
                        textAlign: TextAlign.center,
                      ),
                    );
                  }
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 60),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  var members = snapshot.data!;
                  if (_rankFilter != 'all') {
                    members =
                        members.where((m) => m.rank == _rankFilter).toList();
                  }
                  if (_search.isNotEmpty) {
                    members = members
                        .where((m) =>
                            m.name.toLowerCase().contains(_search) ||
                            m.rollNumber.toLowerCase().contains(_search) ||
                            m.role.toLowerCase().contains(_search))
                        .toList();
                  }
                  if (members.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 60),
                      child:
                          Text('No members found.', style: AppTextStyles.body),
                    );
                  }
                  return Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: members
                        .map((m) => _MemberCard(member: m, isMobile: isMobile))
                        .toList(),
                  );
                },
              ),
            ),
            const SizedBox(height: 60),
            const AppFooter(),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final selected = _rankFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _rankFilter = value),
      selectedColor: AppColors.cyan.withValues(alpha: 0.18),
      backgroundColor: AppColors.surfaceAlt,
      labelStyle:
          TextStyle(color: selected ? AppColors.cyan : AppColors.textSecondary),
      side: BorderSide(color: selected ? AppColors.cyan : AppColors.border),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Member member;
  final bool isMobile;
  const _MemberCard({required this.member, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isMobile ? double.infinity : 360,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.surfaceAlt,
                  backgroundImage: member.photoUrl.isNotEmpty
                      ? NetworkImage(member.photoUrl)
                      : null,
                  child: member.photoUrl.isEmpty
                      ? Text(member.name.isNotEmpty ? member.name[0] : '?')
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: AppTextStyles.bodyStrong),
                      Text(member.rollNumber,
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.cyan)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (member.role.isNotEmpty) _tag(member.role, AppColors.purple),
                if (member.year.isNotEmpty) _tag(member.year, AppColors.green),
              ],
            ),
            const SizedBox(height: 10),
            Text(member.bio,
                style: AppTextStyles.body,
                maxLines: 4,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 10),
            Text(member.branch, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _tag(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, color: color, fontWeight: FontWeight.w600)),
      );
}
