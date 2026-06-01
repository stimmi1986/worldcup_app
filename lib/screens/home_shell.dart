import 'package:flutter/material.dart';
import 'game_of_day_screen.dart';
import 'fixtures_screen.dart';
import 'teams_screen.dart';
import 'stats_screen.dart';
import 'bracket_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _titles = [
    'Í dag',
    'Leikir',
    'Lið',
    'Tölfræði',
    'Útsláttarkeppni'
  ];

  final List<Widget> _pages = const [
    GameOfDayView(),
    FixturesView(),
    TeamsView(),
    StatsView(),
    BracketView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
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
          child: IndexedStack(index: _index, children: _pages),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0E1E3A),
        indicatorColor: const Color(0xFF1E88E5),
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Í dag'),
          NavigationDestination(
              icon: Icon(Icons.sports_soccer), label: 'Leikir'),
          NavigationDestination(icon: Icon(Icons.groups), label: 'Lið'),
          NavigationDestination(
              icon: Icon(Icons.leaderboard), label: 'Tölfræði'),
          NavigationDestination(
              icon: Icon(Icons.account_tree), label: 'Útsláttur'),
        ],
      ),
    );
  }
}