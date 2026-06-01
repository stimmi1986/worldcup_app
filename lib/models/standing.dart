import 'match.dart'; // endurnýtum Team

class StandingRow {
  final int position;
  final Team team;
  final int playedGames;
  final int won;
  final int draw;
  final int lost;
  final int points;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;

  StandingRow({
    required this.position,
    required this.team,
    required this.playedGames,
    required this.won,
    required this.draw,
    required this.lost,
    required this.points,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
  });

  factory StandingRow.fromJson(Map<String, dynamic> json) {
    return StandingRow(
      position: json['position'] as int,
      team: Team.fromJson(json['team'] as Map<String, dynamic>),
      playedGames: json['playedGames'] as int? ?? 0,
      won: json['won'] as int? ?? 0,
      draw: json['draw'] as int? ?? 0,
      lost: json['lost'] as int? ?? 0,
      points: json['points'] as int? ?? 0,
      goalsFor: json['goalsFor'] as int? ?? 0,
      goalsAgainst: json['goalsAgainst'] as int? ?? 0,
      goalDifference: json['goalDifference'] as int? ?? 0,
    );
  }
}

class StandingGroup {
  final String group;
  final String type;
  final List<StandingRow> table;

  StandingGroup({
    required this.group,
    required this.type,
    required this.table,
  });

  factory StandingGroup.fromJson(Map<String, dynamic> json) {
    return StandingGroup(
      group: json['group'] as String? ?? '',
      type: json['type'] as String? ?? 'TOTAL',
      table: (json['table'] as List<dynamic>)
          .map((r) => StandingRow.fromJson(r as Map<String, dynamic>))
          .toList(),
    );
  }
}