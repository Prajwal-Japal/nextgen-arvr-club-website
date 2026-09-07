import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_navbar.dart';
import '../../core/widgets/app_footer.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/section_badge.dart';
import '../../models/esports_team_model.dart';
import '../../services/data_service.dart';
import '../../utils/responsive.dart';

class EsportsHubScreen extends StatefulWidget {
  const EsportsHubScreen({super.key});

  @override
  State<EsportsHubScreen> createState() => _EsportsHubScreenState();
}

class _EsportsHubScreenState extends State<EsportsHubScreen> {
  late Future<List<EsportsTeam>> _future;

  @override
  void initState() {
    super.initState();
    _future = DataService.getEsportsTeams();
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
                      label: 'Collegiate Esports Arena',
                      icon: Icons.local_fire_department,
                      color: AppColors.pink),
                  const SizedBox(height: 16),
                  ShaderMask(
                    shaderCallback: (rect) =>
                        AppColors.gradientEsports.createShader(rect),
                    child: Text('NextGen E-Sports Hub',
                        style: AppTextStyles.h1.copyWith(color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  Text(
                      'Live tournament standings, computed from match results.',
                      style: AppTextStyles.body),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _future = DataService.getEsportsTeams()),
                    icon: const Icon(Icons.refresh,
                        size: 16, color: AppColors.textSecondary),
                    label: const Text('Refresh',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 24),
                  FutureBuilder<List<EsportsTeam>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 60),
                          child: Text(
                            'Could not load standings:\n${snapshot.error}',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.red),
                            textAlign: TextAlign.center,
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 60),
                          child: CircularProgressIndicator(),
                        );
                      }
                      final teams = snapshot.data!;
                      if (teams.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                              'Standings will appear here once teams are added.',
                              style: AppTextStyles.body),
                        );
                      }
                      return _StandingsTable(teams: teams, isMobile: isMobile);
                    },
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

class _StandingsTable extends StatelessWidget {
  final List<EsportsTeam> teams;
  final bool isMobile;
  const _StandingsTable({required this.teams, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(AppColors.surfaceAlt),
          columns: const [
            DataColumn(label: Text('Rank')),
            DataColumn(label: Text('Team')),
            DataColumn(label: Text('Captain')),
            DataColumn(label: Text('Matches')),
            DataColumn(label: Text('Wins')),
            DataColumn(label: Text('Kills')),
            DataColumn(label: Text('Total Points')),
          ],
          rows: List.generate(teams.length, (i) {
            final t = teams[i];
            final rank = i + 1;
            final color = rank == 1
                ? AppColors.amber
                : rank == 2
                    ? AppColors.textSecondary
                    : rank == 3
                        ? AppColors.pink
                        : AppColors.textMuted;
            return DataRow(cells: [
              DataCell(Text('#$rank',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700))),
              DataCell(Text('${t.name} (${t.tag})',
                  style: AppTextStyles.bodyStrong)),
              DataCell(Text(t.captain, style: AppTextStyles.body)),
              DataCell(Text('${t.matches}', style: AppTextStyles.body)),
              DataCell(Text('${t.wins}', style: AppTextStyles.body)),
              DataCell(Text('${t.kills}', style: AppTextStyles.body)),
              DataCell(Text('${t.totalPoints}',
                  style: AppTextStyles.bodyStrong
                      .copyWith(color: AppColors.cyan))),
            ]);
          }),
        ),
      ),
    );
  }
}
