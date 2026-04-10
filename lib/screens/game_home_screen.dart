import 'package:flutter/material.dart';
import '../services/game_location_service.dart';
import '../services/game_service.dart';
import 'game_chatbot_screen.dart';
import 'game_login_screen.dart';
import 'game_screen.dart';
import 'leaderboard_screen.dart';

class GameHomeScreen extends StatefulWidget {
  final String username;
  const GameHomeScreen({super.key, required this.username});

  @override
  State<GameHomeScreen> createState() => _GameHomeScreenState();
}

class _GameHomeScreenState extends State<GameHomeScreen> {
  String? _city;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final city = await GameLocationService.getCity();
    final best = await GameService.getBestScore(widget.username);
    if (!mounted) return;
    setState(() {
      _city = city;
      _best = best;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Color Blitz')),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF1F2833)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text('Welcome',
                      style: TextStyle(color: Colors.white70, fontSize: 12)),
                  Text(widget.username,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.play_arrow_rounded),
              title: const Text('Play Game'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GameScreen(username: widget.username),
                  ),
                ).then((_) => _load());
              },
            ),
            ListTile(
              leading: const Icon(Icons.emoji_events_rounded),
              title: const Text('Leaderboard'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy_rounded),
              title: const Text('Game Assistant'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GameChatbotScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const GameLoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ready, ${widget.username}?',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _city != null ? 'Playing from $_city' : 'Location unavailable',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 24),
            Card(
              color: const Color(0xFF1F2833),
              child: ListTile(
                leading: const Icon(Icons.star_rounded, color: Color(0xFF66FCF1)),
                title: const Text('Best Score'),
                subtitle: Text('$_best points'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: const Color(0xFF1F2833),
              child: const ListTile(
                leading:
                    Icon(Icons.info_outline_rounded, color: Color(0xFF66FCF1)),
                title: Text('How to play'),
                subtitle: Text(
                  'Tap the card that matches the target color name before timer ends.',
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GameScreen(username: widget.username),
                    ),
                  ).then((_) => _load());
                },
                icon: const Icon(Icons.sports_esports_rounded),
                label: const Text('Start Game'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
