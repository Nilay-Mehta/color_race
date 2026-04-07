import 'package:flutter/material.dart';
import 'dart:math';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _messages.add({
      'role': 'assistant',
      'text':
          "Hey! 👋 I'm your Music Assistant. Ask me anything — mood-based recommendations, what's in a playlist, or just what to listen to right now! 🎵",
    });
  }

  String _getResponse(String input) {
    final text = input.toLowerCase();

    if (text.contains('hi') || text.contains('hello') || text.contains('hey'))
      return "Hey there! 🎵 Ready to find your perfect soundtrack? Tell me your mood or what you're up to!";

    if (text.contains('sad') ||
        text.contains('cry') ||
        text.contains('emotional') ||
        text.contains('heartbreak'))
      return "I hear you 💙 Try **Chill Vibes** — Tenderness and Jazzy Frenchy will help you feel better. Sometimes music is the best therapy.";

    if (text.contains('happy') ||
        text.contains('great') ||
        text.contains('amazing') ||
        text.contains('good mood'))
      return "Love the energy! 😊 **Top Hits** is calling your name — Sunny and Happy Rock are absolute bangers for a good mood!";

    if (text.contains('stress') ||
        text.contains('anxious') ||
        text.contains('overwhelm'))
      return "Take a deep breath 🌿 **Chill Vibes** was made for moments like this. Acoustic Breeze and Tenderness will calm you right down.";

    if (text.contains('workout') ||
        text.contains('gym') ||
        text.contains('exercise') ||
        text.contains('run'))
      return "Let's get it! 💪 **Workout Mix** has Energy, Happy Rock, and Little Idea — perfect to keep you pumped. Go crush it!";

    if (text.contains('study') ||
        text.contains('focus') ||
        text.contains('concentrate') ||
        text.contains('work'))
      return "Focus mode activated 🧠 **Focus Flow** is your best bet — Creative Minds and Little Idea are great for deep concentration.";

    if (text.contains('sleep') ||
        text.contains('relax') ||
        text.contains('chill') ||
        text.contains('calm'))
      return "Time to unwind 🌙 **Chill Vibes** is perfect — Jazzy Frenchy and Tenderness will ease you into relaxation mode.";

    if (text.contains('party') ||
        text.contains('dance') ||
        text.contains('hype'))
      return "Let's gooo! 🎉 **Top Hits** is your playlist — Sunny and Happy Rock will get everyone moving!";

    if (text.contains('morning') ||
        text.contains('wake up') ||
        text.contains('breakfast'))
      return "Good morning! ☀️ Start with **Workout Mix** to get energized, or **Focus Flow** for a calm productive start.";

    if (text.contains('night') ||
        text.contains('evening') ||
        text.contains('late'))
      return "Evening vibes 🌆 **Chill Vibes** is perfect for winding down — Acoustic Breeze and Tenderness are great for late night listening.";

    if (text.contains('top hits'))
      return "🌟 **Top Hits** has 4 bangers: Acoustic Breeze, Sunny, Energy, and Happy Rock. Great for upbeat crowd favorites!";

    if (text.contains('chill vibes'))
      return "😌 **Chill Vibes** has: Acoustic Breeze, Creative Minds, Tenderness, and Jazzy Frenchy. Perfect for relaxing or studying.";

    if (text.contains('workout mix'))
      return "💪 **Workout Mix** has: Energy, Happy Rock, Little Idea, and Sunny. High energy tracks to keep you motivated!";

    if (text.contains('focus flow'))
      return "🧠 **Focus Flow** has: Creative Minds, Tenderness, Jazzy Frenchy, and Little Idea. Great for deep work sessions.";

    if (text.contains('playlist') ||
        text.contains('what do you have') ||
        text.contains('what songs'))
      return "We have 4 playlists 🎶\n• 🌟 Top Hits — upbeat bangers\n• 😌 Chill Vibes — relax & unwind\n• 💪 Workout Mix — high energy\n• 🧠 Focus Flow — study & work\n\nTap any on the home screen to start!";

    if (text.contains('radio') || text.contains('live'))
      return "📻 Check out **Live Radio** in your Library! We have 30+ live Indian radio stations streaming right now.";

    if (text.contains('favorite') ||
        text.contains('liked') ||
        text.contains('saved'))
      return "❤️ Tap the heart icon while a song is playing to like it! Find all your liked songs in **Liked Songs** under Library.";

    if (text.contains('recommend') ||
        text.contains('suggest') ||
        text.contains('what should') ||
        text.contains('what to listen')) {
      final hour = DateTime.now().hour;
      if (hour < 9)
        return "Good morning! ☀️ I'd suggest **Focus Flow** to start your day with clarity.";
      if (hour < 12)
        return "Morning energy! 💪 **Workout Mix** is perfect right now — get that momentum going!";
      if (hour < 17)
        return "Afternoon session 🎵 **Top Hits** will keep your energy up and mood high!";
      if (hour < 21)
        return "Evening time 🌆 Wind down with **Chill Vibes** — perfect for the end of the day.";
      return "Late night 🌙 **Chill Vibes** is calling — Tenderness and Jazzy Frenchy are perfect right now.";
    }

    if (text.contains('thank'))
      return "Happy to help! 🎵 Enjoy the music! Don't forget to ❤️ your favourite songs!";

    if (text.contains('who are you') || text.contains('what are you'))
      return "I'm your Music Assistant 🤖🎵 I know everything about the playlists and songs in this app. Ask me for recommendations based on your mood or activity!";

    if (text.contains('feature') ||
        text.contains('what can') ||
        text.contains('help'))
      return "Here's what this app can do 🎵\n• 🎧 Play songs & playlists\n• 📻 Live Indian Radio\n• ❤️ Like & save songs\n• 🔍 Search songs\n• 📊 Listening Stats\n• 🎨 Audio Visualizer\n• 📍 Location-aware recommendations\n• 🤖 Chat with me!";

    if (text.contains('jazz') || text.contains('jazzy'))
      return "🎷 Jazzy Frenchy is a smooth jazz track — perfect for late evenings. Find it in Chill Vibes and Focus Flow!";

    if (text.contains('acoustic'))
      return "🎸 Acoustic Breeze is calm and soothing — it's in Top Hits and Chill Vibes. Perfect for a quiet moment.";

    if (text.contains('sunny'))
      return "☀️ Sunny is upbeat and cheerful — in Top Hits and Workout Mix. Guaranteed to lift your mood!";

    if (text.contains('energy'))
      return "⚡ Energy is a high-tempo track perfect for workouts. Find it in Top Hits and Workout Mix!";

    final fallbacks = [
      "Hmm, not sure about that! 🤔 Tell me your mood and I'll find the perfect playlist for you.",
      "I'm best at music recommendations! 🎵 How are you feeling right now?",
      "Let me help you find something great! 🎶 Are you working, relaxing, or working out?",
    ];
    return fallbacks[Random().nextInt(fallbacks.length)];
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 700));

    if (mounted) {
      setState(() {
        _messages.add({'role': 'assistant', 'text': _getResponse(text)});
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  final List<String> _suggestions = [
    "What should I listen to? 🎵",
    "Recommend something chill 😌",
    "I want to work out 💪",
    "Help me focus 🧠",
    "What playlists do you have?",
    "Something happy 😊",
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1DB954),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.smart_toy_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Music Assistant",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                Text("Always here to help 🎵",
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) return _buildTypingIndicator();
                final msg = _messages[index];
                return _buildMessage(msg['text']!, msg['role'] == 'user');
              },
            ),
          ),
          if (_messages.length <= 2)
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => _sendMessage(_suggestions[index]),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1DB954).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF1DB954).withOpacity(0.4)),
                      ),
                      child: Text(_suggestions[index],
                          style: const TextStyle(
                              color: Color(0xFF1DB954), fontSize: 12)),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: BoxDecoration(
              color: const Color(0xFF121212),
              border:
                  Border(top: BorderSide(color: Colors.grey[900]!, width: 0.5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey[800]!, width: 0.5),
                    ),
                    child: TextField(
                      controller: _controller,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Ask me anything...",
                        hintStyle: TextStyle(color: Colors.grey[600]),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                      ),
                      onSubmitted: _sendMessage,
                      textInputAction: TextInputAction.send,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () => _sendMessage(_controller.text),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1DB954),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.black, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isUser) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF1DB954) : const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: isUser
                  ? const Color(0xFF1DB954).withOpacity(0.2)
                  : Colors.black26,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? Colors.black : Colors.white,
            fontSize: 14,
            height: 1.4,
            fontWeight: isUser ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: Duration(milliseconds: 600 + (i * 200)),
              builder: (context, value, _) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1DB954)
                        .withOpacity(0.4 + (0.6 * value)),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
