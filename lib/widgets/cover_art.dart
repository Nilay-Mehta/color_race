import 'package:flutter/material.dart';

class CoverArt extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  const CoverArt({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) {
          return Container(
            width: width,
            height: height,
            color: const Color(0xFF1E1E1E),
            alignment: Alignment.center,
            child: const Icon(
              Icons.music_note_rounded,
              color: Color(0xFF1DB954),
              size: 24,
            ),
          );
        },
      ),
    );
  }
}
