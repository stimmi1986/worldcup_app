import 'package:flutter/material.dart';
import '../models/standing.dart';
import '../services/world_cup_service.dart';
import 'fixtures_screen.dart';

class StandingsView extends StatefulWidget {
  const StandingsView({super.key});

  @override
  State<StandingsView> createState() => _StandingsViewState();
}

class _StandingsViewState extends State<StandingsView> {
  final service = WorldCupService();
  late Future<List<StandingGroup>> _future;

  @override
  void initState() {
    super.initState();
    _future = service.getStandings();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<StandingGroup>>(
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
        final groups = snapshot.data ?? [];
        if (groups.isEmpty) {
          return const Center(
              child: Text('Engin staða ennþá',
                  style: TextStyle(color: Colors.white54)));
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          itemCount: groups.length,
          itemBuilder: (context, i) => _GroupTable(group: groups[i]),
        );
      },
    );
  }
}

class _GroupTable extends StatelessWidget {
  final StandingGroup group;
  const _GroupTable({required this.group});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                group.group.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    letterSpacing: 0.5),
              ),
            ),
          ),
          const _HeaderRow(),
          for (final row in group.table) _TeamRow(row: row),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
        color: Colors.white38, fontSize: 11, fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Row(
        children: [
          const SizedBox(width: 20),
          const SizedBox(width: 38),
          const Expanded(child: Text('Lið', style: style)),
          _cell('L', style),
          _cell('U', style),
          _cell('J', style),
          _cell('T', style),
          _cell('+/-', style),
          _cell('Stig', style),
        ],
      ),
    );
  }

  Widget _cell(String t, TextStyle s) =>
      SizedBox(width: 28, child: Text(t, textAlign: TextAlign.center, style: s));
}

class _TeamRow extends StatelessWidget {
  final StandingRow row;
  const _TeamRow({required this.row});

  @override
  Widget build(BuildContext context) {
    // Topp 2 komast áfram — grænn kantur
    final qualifies = row.position <= 2;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: qualifies ? const Color(0xFF4CAF50) : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(9, 8, 12, 8),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text('${row.position}',
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
          ),
          TeamCrest(url: row.team.crest, width: 30, height: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              row.team.name,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
          _cell('${row.playedGames}'),
          _cell('${row.won}'),
          _cell('${row.draw}'),
          _cell('${row.lost}'),
          _cell(row.goalDifference >= 0
              ? '+${row.goalDifference}'
              : '${row.goalDifference}'),
          _cell('${row.points}', bold: true),
        ],
      ),
    );
  }

  Widget _cell(String t, {bool bold = false}) => SizedBox(
        width: 28,
        child: Text(
          t,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: bold ? Colors.white : Colors.white70,
            fontSize: 13,
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      );
}