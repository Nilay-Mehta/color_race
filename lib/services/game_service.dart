import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameService {
  static const _scoresKey = 'game_scores';

  static Future<void> saveScore(String username, int score) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scoresKey) ?? '{}';
    final Map<String, dynamic> scores = json.decode(raw);
    final current = (scores[username] ?? 0) as int;
    if (score > current) {
      scores[username] = score;
      await prefs.setString(_scoresKey, json.encode(scores));
    }
  }

  static Future<int> getBestScore(String username) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scoresKey) ?? '{}';
    final Map<String, dynamic> scores = json.decode(raw);
    return (scores[username] ?? 0) as int;
  }

  static Future<List<MapEntry<String, int>>> getLeaderboard() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scoresKey) ?? '{}';
    final Map<String, dynamic> scores = json.decode(raw);
    final list = scores.entries
        .map((e) => MapEntry(e.key, (e.value as num).toInt()))
        .toList();
    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }
}
