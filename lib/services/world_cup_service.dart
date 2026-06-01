import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/match.dart';
import '../models/standing.dart';
import '../models/scorer.dart';

class WorldCupService {
  static const String baseUrl = 'http://10.0.2.2:8080/api/wc';

  Future<List<Match>> getMatches() async {
    final response = await http.get(Uri.parse('$baseUrl/matches'));
    if (response.statusCode != 200) {
      throw Exception('Mistókst að sækja leiki: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final matches = data['matches'] as List<dynamic>;
    return matches
        .map((m) => Match.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  Future<List<StandingGroup>> getStandings() async {
    final response = await http.get(Uri.parse('$baseUrl/standings'));
    if (response.statusCode != 200) {
      throw Exception('Mistókst að sækja stöðu: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['standings'] as List<dynamic>;
    return list
        .map((s) => StandingGroup.fromJson(s as Map<String, dynamic>))
        .where((g) => g.type == 'TOTAL')
        .toList();
  }

  Future<List<Scorer>> getScorers() async {
    final response = await http.get(Uri.parse('$baseUrl/scorers'));
    if (response.statusCode != 200) {
      throw Exception('Mistókst að sækja markahæstu: ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final list = data['scorers'] as List<dynamic>;
    return list
        .map((s) => Scorer.fromJson(s as Map<String, dynamic>))
        .toList();
  }
}