class Team {
  final int id;
  final String name;
  final String shortName;
  final String tla;
  final String? crest;

  Team({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tla,
    this.crest,
  });

  factory Team.fromJson(Map<String, dynamic> json) {
    return Team(
      id: json['id'] as int,
      name: json['name'] as String,
      shortName: json['shortName'] as String? ?? json['name'] as String,
      tla: json['tla'] as String? ?? '',
      crest: json['crest'] as String?,
    );
  }
}

class Score {
  final String? winner;
  final int? homeFullTime;
  final int? awayFullTime;

  Score({this.winner, this.homeFullTime, this.awayFullTime});

  factory Score.fromJson(Map<String, dynamic> json) {
    final fullTime = json['fullTime'] as Map<String, dynamic>? ?? {};
    return Score(
      winner: json['winner'] as String?,
      homeFullTime: fullTime['home'] as int?,
      awayFullTime: fullTime['away'] as int?,
    );
  }
}

class Match {
  final int id;
  final DateTime utcDate;
  final String status;
  final String stage;
  final String? group;
  final int? matchday;
  final Team? homeTeam;
  final Team? awayTeam;
  final Score score;

  Match({
    required this.id,
    required this.utcDate,
    required this.status,
    required this.stage,
    this.group,
    this.matchday,
    this.homeTeam,
    this.awayTeam,
    required this.score,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    Team? parseTeam(dynamic t) {
      if (t == null || t['id'] == null) return null;
      return Team.fromJson(t as Map<String, dynamic>);
    }

    return Match(
      id: json['id'] as int,
      utcDate: DateTime.parse(json['utcDate'] as String),
      status: json['status'] as String,
      stage: json['stage'] as String,
      group: json['group'] as String?,
      matchday: json['matchday'] as int?,
      homeTeam: parseTeam(json['homeTeam']),
      awayTeam: parseTeam(json['awayTeam']),
      score: Score.fromJson(json['score'] as Map<String, dynamic>),
    );
  }
}