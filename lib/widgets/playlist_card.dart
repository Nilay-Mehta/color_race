import 'package:flutter/material.dart';

class PlaylistCard extends StatelessWidget {
  final String title;

  const PlaylistCard({super.key, required this.title});

  IconData get _icon {
    switch (title) {
      case "Top Hits":
        return Icons.star_rounded;
      case "Chill Vibes":
        return Icons.spa_rounded;
      case "Workout Mix":
        return Icons.fitness_center_rounded;
      case "Focus Flow":
        return Icons.headphones_rounded;
      default:
        return Icons.music_note_rounded;
    }
  }

  List<Color> get _gradient {
    switch (title) {
      case "Top Hits":
        return [const Color(0xFFFF6B35), const Color(0xFFFF1744)];
      case "Chill Vibes":
        return [const Color(0xFF1A237E), const Color(0xFF7B1FA2)];
      case "Workout Mix":
        return [const Color(0xFFE65100), const Color(0xFFBF360C)];
      case "Focus Flow":
        return [const Color(0xFF00695C), const Color(0xFF1B5E20)];
      default:
        return [Colors.grey[850]!, Colors.grey[900]!];
    }
  }

  String get _subtitle {
    switch (title) {
      case "Top Hits":
        return "4 songs • Charts";
      case "Chill Vibes":
        return "4 songs • Relax";
      case "Workout Mix":
        return "4 songs • Energy";
      case "Focus Flow":
        return "4 songs • Study";
      default:
        return "Tap to play";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradient,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _gradient[0].withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon, color: Colors.white, size: 28),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _subtitle,
            style:
                TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
