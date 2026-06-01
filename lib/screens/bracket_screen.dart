import 'package:flutter/material.dart';
import '../models/match.dart';
import '../services/world_cup_service.dart';
import 'fixtures_screen.dart'; // TeamCrest + MatchCard

class BracketView extends StatefulWidget {
  const BracketView({super.key});

  @override
  State<BracketView> createState() => _BracketViewState();
}

class _BracketViewState extends State<BracketView> {
  final service = WorldCupService();
  late Future<List<Match>> _future;

  static const _roundOrder = [
    'LAST_32',
    'LAST_16',
    'QUARTER_FINALS',
    'SEMI_FINALS',
    'FINAL',
  ];
  static const _roundLabels = {
    'LAST_32': '32-liða',
    'LAST_16': '16-liða',
    'QUARTER_FINALS': '8-liða',
    'SEMI_FINALS': 'Undanúrslit',
    'FINAL': 'Úrslit',
    'THIRD_PLACE': 'Bronsleikur',
  };

  @override
  void initState() {
    super.initState();
    _future = service.getMatches();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Match>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
              child: Text('Villa: ${snapshot.error}',
                  style: const TextStyle(color: Colors.white)));
        }
        final matches = snapshot.data ?? [];

        final byStage = <String, List<Match>>{};
        for (final m in matches) {
          byStage.putIfAbsent(m.stage, () => []).add(m);
        }
        final rounds = _roundOrder.where(byStage.containsKey).toList();
        if (byStage.containsKey('THIRD_PLACE')) rounds.add('THIRD_PLACE');

        if (rounds.isEmpty) {
          return const Center(
              child: Text('Útsláttarkeppni ekki hafin',
                  style: TextStyle(color: Colors.white54)));
        }

        return OrientationBuilder(
          builder: (context, orientation) {
            return orientation == Orientation.landscape
                ? _buildTree(byStage, rounds)
                : _buildVertical(byStage, rounds);
          },
        );
      },
    );
  }

  Widget _buildVertical(
      Map<String, List<Match>> byStage, List<String> rounds) {
    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Row(
            children: [
              Icon(Icons.screen_rotation, size: 15, color: Colors.white38),
              SizedBox(width: 6),
              Expanded(
                child: Text('Snúðu símanum fyrir tré-útlit',
                    style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
            ],
          ),
        ),
        for (final stage in rounds) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text((_roundLabels[stage] ?? stage).toUpperCase(),
                style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8)),
          ),
          for (final m in byStage[stage]!) MatchCard(match: m),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTree(Map<String, List<Match>> byStage, List<String> rounds) {
    const boxHeight = 70.0;
    const boxGap = 18.0;
    final firstCount = byStage[rounds.first]!.length;
    final totalHeight = firstCount * (boxHeight + boxGap);

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final stage in rounds)
              _RoundColumn(
                label: _roundLabels[stage] ?? stage,
                matches: byStage[stage]!,
                height: totalHeight,
              ),
          ],
        ),
      ),
    );
  }
}

class _RoundColumn extends StatelessWidget {
  final String label;
  final List<Match> matches;
  final double height;
  const _RoundColumn({
    required this.label,
    required this.matches,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(label.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5)),
          ),
          SizedBox(
            height: height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [for (final m in matches) _BracketMatch(match: m)],
            ),
          ),
        ],
      ),
    );
  }
}

class _BracketMatch extends StatelessWidget {
  final Match match;
  const _BracketMatch({required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          _teamLine(match.homeTeam, match.score.homeFullTime),
          const SizedBox(height: 6),
          _teamLine(match.awayTeam, match.score.awayFullTime),
        ],
      ),
    );
  }

  Widget _teamLine(Team? team, int? score) {
    return Row(
      children: [
        TeamCrest(url: team?.crest, width: 22, height: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(team?.tla ?? 'TBD',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
        ),
        if (score != null)
          Text('$score',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
      ],
    );
  }
}