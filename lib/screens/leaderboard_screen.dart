import 'package:flutter/material.dart';
import '../services/game_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: FutureBuilder<List<MapEntry<String, int>>>(
        future: GameService.getLeaderboard(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final scores = snapshot.data!;
          if (scores.isEmpty) {
            return const Center(
              child: Text('No scores yet. Play a round first!'),
            );
          }
          return ListView.separated(
            itemCount: scores.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final entry = scores[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF45A29E),
                  child: Text('${i + 1}'),
                ),
                title: Text(entry.key),
                trailing: Text(
                  '${entry.value}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF66FCF1),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
