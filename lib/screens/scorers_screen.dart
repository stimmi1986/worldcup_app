import 'package:flutter/material.dart';
import '../models/scorer.dart';
import '../services/world_cup_service.dart';
import 'fixtures_screen.dart'; // TeamCrest

class ScorersView extends StatefulWidget {
  const ScorersView({super.key});

  @override
  State<ScorersView> createState() => _ScorersViewState();
}

class _ScorersViewState extends State<ScorersView> {
  final service = WorldCupService();
  late Future<List<Scorer>> _future;

  @override
  void initState() {
    super.initState();
    _future = service.getScorers();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Scorer>>(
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
        final scorers = snapshot.data ?? [];
        if (scorers.isEmpty) {
          return const Center(
              child: Text('Engir markahæstu enn\n(mótið ekki byrjað)',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: scorers.length,
          itemBuilder: (context, i) =>
              _ScorerRow(rank: i + 1, scorer: scorers[i]),
        );
      },
    );
  }
}

class _ScorerRow extends StatelessWidget {
  final int rank;
  final Scorer scorer;
  const _ScorerRow({required this.rank, required this.scorer});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text('$rank',
                style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                    fontWeight: FontWeight.bold)),
          ),
          TeamCrest(url: scorer.team.crest, width: 26, height: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(scorer.player.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500)),
                Text(scorer.team.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              Text('${scorer.goals}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const Text('mörk',
                  style: TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }
}