import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/match.dart';
import '../services/world_cup_service.dart';
import 'fixtures_screen.dart'; // MatchCard

class GameOfDayView extends StatefulWidget {
  const GameOfDayView({super.key});

  @override
  State<GameOfDayView> createState() => _GameOfDayViewState();
}

class _GameOfDayViewState extends State<GameOfDayView> {
  final service = WorldCupService();
  List<Match> _matches = [];
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Endurnýja á 30 sek fresti svo skor og staða uppfærist sjálfkrafa
    _timer = Timer.periodic(
        const Duration(seconds: 30), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel(); // mikilvægt: stöðva tímann þegar skjár lokast
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    try {
      final matches = await service.getMatches();
      if (!mounted) return;
      setState(() {
        _matches = matches;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        if (!silent) _error = '$e';
        _loading = false;
      });
    }
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
          child: Text('Villa: $_error',
              style: const TextStyle(color: Colors.white)));
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final live = _matches
        .where((m) => m.status == 'IN_PLAY' || m.status == 'PAUSED')
        .toList()
      ..sort((a, b) => a.utcDate.compareTo(b.utcDate));

    final todayMatches = _matches
        .where((m) =>
            _sameDay(m.utcDate.toLocal(), now) &&
            m.status != 'IN_PLAY' &&
            m.status != 'PAUSED')
        .toList()
      ..sort((a, b) => a.utcDate.compareTo(b.utcDate));

    final upcoming = _matches.where((m) {
      final d = m.utcDate.toLocal();
      return DateTime(d.year, d.month, d.day).isAfter(today);
    }).toList()
      ..sort((a, b) => a.utcDate.compareTo(b.utcDate));
    final nextMatches = upcoming.take(20).toList();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        children: [
          if (live.isNotEmpty) ...[
            const _SectionLabel('Í BEINNI', color: Color(0xFFFF5252)),
            for (final m in live) MatchCard(match: m),
          ],
          const _SectionLabel('Í DAG'),
          if (todayMatches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text('Engir leikir í dag',
                  style: TextStyle(color: Colors.white54)),
            )
          else
            for (final m in todayMatches) MatchCard(match: m),
          const _SectionLabel('NÆSTU LEIKIR'),
          ..._buildUpcomingByDate(nextMatches),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  List<Widget> _buildUpcomingByDate(List<Match> matches) {
    final widgets = <Widget>[];
    String? lastDate;
    for (final m in matches) {
      final d = m.utcDate.toLocal();
      final label = DateFormat('EEEE d. MMM').format(d);
      if (label != lastDate) {
        widgets.add(Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(label,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
        ));
        lastDate = label;
      }
      widgets.add(MatchCard(match: m));
    }
    return widgets;
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _SectionLabel(this.text, {this.color = Colors.white54});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Text(text,
            style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8)),
      );
}