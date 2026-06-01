import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../models/match.dart';
import '../services/world_cup_service.dart';

class FixturesView extends StatefulWidget {
  const FixturesView({super.key});

  @override
  State<FixturesView> createState() => _FixturesViewState();
}

class _FixturesViewState extends State<FixturesView> {
  final service = WorldCupService();
  late Future<List<Match>> _matchesFuture;
  String? _selectedGroup;

  @override
  void initState() {
    super.initState();
    _matchesFuture = service.getMatches();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _GroupChips(
          selected: _selectedGroup,
          onSelect: (g) => setState(() => _selectedGroup = g),
        ),
        Expanded(
          child: FutureBuilder<List<Match>>(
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
              var matches = snapshot.data ?? [];
              if (_selectedGroup != null) {
                matches =
                    matches.where((m) => m.group == _selectedGroup).toList();
              }
              final sections = _buildSections(matches);
              if (sections.isEmpty) {
                return const Center(
                    child: Text('Engir leikir',
                        style: TextStyle(color: Colors.white54)));
              }
              return CustomScrollView(
                slivers: [
                  for (final section in sections) ...[
                    SliverToBoxAdapter(
                        child: _SectionHeader(title: section.key)),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) => MatchCard(match: section.value[i]),
                        childCount: section.value.length,
                      ),
                    ),
                  ],
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<MapEntry<String, List<Match>>> _buildSections(List<Match> matches) {
    final map = <String, List<Match>>{};
    for (final m in matches) {
      map.putIfAbsent(_sectionTitle(m), () => []).add(m);
    }
    final entries = map.entries.toList();
    entries.sort((a, b) => _rank(a.value.first).compareTo(_rank(b.value.first)));
    return entries;
  }

  String _sectionTitle(Match m) {
    final raw = m.group ?? m.stage;
    return raw
        .split('_')
        .map((w) => w[0] + w.substring(1).toLowerCase())
        .join(' ');
  }

  int _rank(Match m) {
    if (m.group != null) {
      return m.group!.codeUnitAt(m.group!.length - 1) - 65;
    }
    const order = {
      'LAST_32': 100, 'LAST_16': 101, 'QUARTER_FINALS': 102,
      'SEMI_FINALS': 103, 'THIRD_PLACE': 104, 'FINAL': 105,
    };
    return order[m.stage] ?? 200;
  }
}

class _GroupChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelect;
  const _GroupChips({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    const groups = ['A','B','C','D','E','F','G','H','I','J','K','L'];
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _chip('Allir', selected == null, () => onSelect(null)),
          for (final g in groups)
            _chip('Group $g', selected == 'GROUP_$g', () => onSelect('GROUP_$g')),
        ],
      ),
    );
  }

  Widget _chip(String label, bool active, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => onTap(),
        backgroundColor: const Color(0x14FFFFFF),
        selectedColor: const Color(0xFF1E88E5),
        labelStyle: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontWeight: FontWeight.w500),
        side: BorderSide.none,
        showCheckmark: false,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white54,
            letterSpacing: 0.8),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  final Match match;
  const MatchCard({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0x14FFFFFF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                _TeamRow(team: match.homeTeam, score: match.score.homeFullTime),
                const SizedBox(height: 12),
                _TeamRow(team: match.awayTeam, score: match.score.awayFullTime),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 40, color: const Color(0x1AFFFFFF)),
          const SizedBox(width: 14),
          _TimeColumn(match: match),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  final Team? team;
  final int? score;
  const _TeamRow({required this.team, required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TeamCrest(url: team?.crest),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            team?.name ?? 'TBD',
            style: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500, color: Colors.white),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (score != null)
          Text('$score',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
      ],
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final Match match;
  const _TimeColumn({required this.match});

  @override
  Widget build(BuildContext context) {
    final local = match.utcDate.toLocal();
    final isLive = match.status == 'IN_PLAY' || match.status == 'PAUSED';

    if (isLive) {
      return const Text('LIVE',
          style: TextStyle(
              color: Color(0xFFFF5252),
              fontWeight: FontWeight.bold,
              fontSize: 13));
    }
    if (match.status == 'FINISHED') {
      return const SizedBox(
        width: 52,
        child: Text('Lokið',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 12)),
      );
    }
    return SizedBox(
      width: 52,
      child: Column(
        children: [
          Text(DateFormat('d MMM').format(local),
              style: const TextStyle(color: Colors.white54, fontSize: 11)),
          const SizedBox(height: 2),
          Text(DateFormat('HH:mm').format(local),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class TeamCrest extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  const TeamCrest({
    super.key,
    required this.url,
    this.width = 30,
    this.height = 22,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return SizedBox(
        width: width,
        height: height,
        child: Icon(Icons.shield_outlined, size: height, color: Colors.white24),
      );
    }
    final Widget img = url!.toLowerCase().endsWith('.svg')
        ? SvgPicture.network(url!,
            width: width,
            height: height,
            fit: BoxFit.cover,
            placeholderBuilder: (_) => const SizedBox.shrink())
        : Image.network(url!,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(Icons.shield_outlined,
                size: height, color: Colors.white24));
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(width: width, height: height, child: img),
    );
  }
}