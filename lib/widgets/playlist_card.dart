import 'package:flutter/material.dart';
import 'cover_art.dart';

class PlaylistCard extends StatelessWidget {
  final String title;
  final String imagePath;
  final String subtitle;
  final Color moodColor;

  const PlaylistCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.subtitle,
    required this.moodColor,
  });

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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: moodColor.withOpacity(0.28),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: SizedBox()),
          Positioned.fill(
            child: CoverArt(
              path: imagePath,
              width: double.infinity,
              height: double.infinity,
              radius: 16,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, color: Colors.white, size: 18),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style:
                      TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
