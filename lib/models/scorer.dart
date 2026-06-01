import 'match.dart'; // Team

class Player {
  final int id;
  final String name;
  final String? nationality;

  Player({required this.id, required this.name, this.nationality});

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as int,
      name: json['name'] as String? ?? 'Óþekktur',
      nationality: json['nationality'] as String?,
    );
  }
}

class Scorer {
  final Player player;
  final Team team;
  final int goals;
  final int? assists;
  final int? playedMatches;

  Scorer({
    required this.player,
    required this.team,
    required this.goals,
    this.assists,
    this.playedMatches,
  });

  factory Scorer.fromJson(Map<String, dynamic> json) {
    return Scorer(
      player: Player.fromJson(json['player'] as Map<String, dynamic>),
      team: Team.fromJson(json['team'] as Map<String, dynamic>),
      goals: json['goals'] as int? ?? 0,
      assists: json['assists'] as int?,
      playedMatches: json['playedMatches'] as int?,
    );
  }
}