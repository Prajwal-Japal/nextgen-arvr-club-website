class EsportsTeam {
  final String id;
  final String name;
  final String tag;
  final String captain;
  final int matches;
  final int wins;
  final int kills;
  final int placementPts;
  final int killPts;

  EsportsTeam({
    required this.id,
    required this.name,
    required this.tag,
    required this.captain,
    this.matches = 0,
    this.wins = 0,
    this.kills = 0,
    this.placementPts = 0,
    this.killPts = 0,
  });

  int get totalPoints => placementPts + killPts;

  factory EsportsTeam.fromMap(Map<String, dynamic> map) => EsportsTeam(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        tag: map['tag'] ?? '',
        captain: map['captain'] ?? '',
        matches: map['matches'] ?? 0,
        wins: map['wins'] ?? 0,
        kills: map['kills'] ?? 0,
        placementPts: map['placement_pts'] ?? 0,
        killPts: map['kill_pts'] ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'tag': tag,
        'captain': captain,
        'matches': matches,
        'wins': wins,
        'kills': kills,
        'placement_pts': placementPts,
        'kill_pts': killPts,
      };
}
