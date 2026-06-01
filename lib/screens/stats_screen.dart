import 'package:flutter/material.dart';
import 'standings_screen.dart';
import 'scorers_screen.dart';

class StatsView extends StatelessWidget {
  const StatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Stöðutafla'),
              Tab(text: 'Markahæstu'),
            ],
            indicatorColor: Color(0xFF1E88E5),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
          ),
          Expanded(
            child: TabBarView(
              children: const [StandingsView(), ScorersView()],
            ),
          ),
        ],
      ),
    );
  }
}