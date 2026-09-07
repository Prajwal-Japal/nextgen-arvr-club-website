import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/gradient_button.dart';
import '../../models/esports_team_model.dart';
import '../../services/data_service.dart';

class AdminEsportsScreen extends StatefulWidget {
  const AdminEsportsScreen({super.key});

  @override
  State<AdminEsportsScreen> createState() => _AdminEsportsScreenState();
}

class _AdminEsportsScreenState extends State<AdminEsportsScreen> {
  final _name = TextEditingController();
  final _tag = TextEditingController();
  final _captain = TextEditingController();
  final _matches = TextEditingController(text: '0');
  final _wins = TextEditingController(text: '0');
  final _kills = TextEditingController(text: '0');
  final _placementPts = TextEditingController(text: '0');
  final _killPts = TextEditingController(text: '0');
  bool _saving = false;
  late Future<List<EsportsTeam>> _teamsFuture;

  @override
  void initState() {
    super.initState();
    _teamsFuture = DataService.getEsportsTeams();
  }

  void _reload() =>
      setState(() => _teamsFuture = DataService.getEsportsTeams());

  Future<void> _addTeam() async {
    if (_name.text.trim().isEmpty) return;
    setState(() => _saving = true);
    await DataService.upsertEsportsTeam(EsportsTeam(
      id: '',
      name: _name.text.trim(),
      tag: _tag.text.trim(),
      captain: _captain.text.trim(),
      matches: int.tryParse(_matches.text) ?? 0,
      wins: int.tryParse(_wins.text) ?? 0,
      kills: int.tryParse(_kills.text) ?? 0,
      placementPts: int.tryParse(_placementPts.text) ?? 0,
      killPts: int.tryParse(_killPts.text) ?? 0,
    ));
    for (final c in [_name, _tag, _captain]) {
      c.clear();
    }
    for (final c in [_matches, _wins, _kills, _placementPts, _killPts]) {
      c.text = '0';
    }
    setState(() => _saving = false);
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('E-Sports Operations', style: AppTextStyles.h1),
        const SizedBox(height: 6),
        Text(
            'Add teams and update match stats — standings on the public hub recalculate automatically.',
            style: AppTextStyles.body),
        const SizedBox(height: 20),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Add / Update Team', style: AppTextStyles.h3),
              const SizedBox(height: 16),
              Wrap(spacing: 12, runSpacing: 12, children: [
                _numField(_name, 'Team name', width: 220, isNumber: false),
                _numField(_tag, 'Tag (e.g. VP)', width: 120, isNumber: false),
                _numField(_captain, 'Captain', width: 200, isNumber: false),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 12, children: [
                _numField(_matches, 'Matches', width: 110),
                _numField(_wins, 'Wins (WWCD)', width: 130),
                _numField(_kills, 'Total kills', width: 120),
                _numField(_placementPts, 'Placement pts', width: 140),
                _numField(_killPts, 'Kill pts', width: 110),
              ]),
              const SizedBox(height: 16),
              GradientButton(
                  label: _saving ? 'Saving...' : 'Save Team',
                  loading: _saving,
                  onPressed: _addTeam),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text('Current Teams', style: AppTextStyles.h3),
        const SizedBox(height: 12),
        FutureBuilder<List<EsportsTeam>>(
          future: _teamsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Could not load teams:\n${snapshot.error}',
                  style: AppTextStyles.body.copyWith(color: AppColors.red));
            }
            if (!snapshot.hasData)
              return const Center(child: CircularProgressIndicator());
            final teams = snapshot.data!;
            if (teams.isEmpty)
              return Text('No teams yet.', style: AppTextStyles.body);
            return Column(
              children: teams
                  .map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${t.name} (${t.tag})',
                                        style: AppTextStyles.bodyStrong),
                                    Text(
                                        '${t.matches} matches • ${t.wins} wins • ${t.totalPoints} pts',
                                        style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.red),
                                onPressed: () async {
                                  await DataService.deleteEsportsTeam(t.id);
                                  _reload();
                                },
                              ),
                            ],
                          ),
                        ),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _numField(TextEditingController c, String label,
      {required double width, bool isNumber = true}) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: c,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
