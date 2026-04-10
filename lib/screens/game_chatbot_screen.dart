import 'package:flutter/material.dart';

class GameChatbotScreen extends StatefulWidget {
  const GameChatbotScreen({super.key});

  @override
  State<GameChatbotScreen> createState() => _GameChatbotScreenState();
}

class _GameChatbotScreenState extends State<GameChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      'role': 'bot',
      'text': 'Hi! I am your game assistant. Ask for tips, rules, or strategy.'
    }
  ];

  String _reply(String input) {
    final q = input.toLowerCase();
    if (q.contains('rule')) {
      return 'Rule: tap the tile that matches the target color name. +10 correct, -5 wrong.';
    }
    if (q.contains('tip') || q.contains('strategy')) {
      return 'Tip: focus on text first, not tile color shade. Read quickly, then tap.';
    }
    if (q.contains('time')) {
      return 'Each round is 30 seconds. Keep a steady rhythm.';
    }
    if (q.contains('score')) {
      return 'Your best score is saved locally and appears in the leaderboard.';
    }
    return 'Try asking: "rules", "tips", "time", or "score".';
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _messages.add({'role': 'bot', 'text': _reply(text)});
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF45A29E)
                          : const Color(0xFF1F2833),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(m['text']!),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask something...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded),
                  onPressed: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
