import 'package:flutter/material.dart';
import '../models/match.dart';
import '../services/world_cup_service.dart';
import 'fixtures_screen.dart';

class TeamsView extends StatefulWidget {
  const TeamsView({super.key});

  @override
  State<TeamsView> createState() => _TeamsViewState();
}

class _TeamsViewState extends State<TeamsView> {
  final service = WorldCupService();
  late Future<List<Match>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture = service.getMatches();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Match>>(
      future: _matchesFuture,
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

        final teamsById = <int, Team>{};
        for (final m in matches) {
          if (m.homeTeam != null) teamsById[m.homeTeam!.id] = m.homeTeam!;
          if (m.awayTeam != null) teamsById[m.awayTeam!.id] = m.awayTeam!;
        }
        final teams = teamsById.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));

        return ListView.builder(
          itemCount: teams.length,
          itemBuilder: (context, i) {
            final team = teams[i];
            return ListTile(
              leading: TeamCrest(url: team.crest),
              title: Text(team.name,
                  style: const TextStyle(color: Colors.white)),
              trailing:
                  const Icon(Icons.chevron_right, color: Colors.white38),
              onTap: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) =>
                      TeamDetailView(team: team, allMatches: matches),
                ));
              },
            );
          },
        );
      },
    );
  }
}

class TeamDetailView extends StatelessWidget {
  final Team team;
  final List<Match> allMatches;
  const TeamDetailView({
    super.key,
    required this.team,
    required this.allMatches,
  });

  @override
  Widget build(BuildContext context) {
    final teamMatches = allMatches
        .where((m) =>
            m.homeTeam?.id == team.id || m.awayTeam?.id == team.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(team.name),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF13294B), Color(0xFF0A1428)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    TeamCrest(url: team.crest, width: 64, height: 46),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(team.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        Text(team.tla,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text('LEIKIR',
                    style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8)),
              ),
              for (final m in teamMatches) MatchCard(match: m),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}