import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../services/db_service.dart';
import 'dart:math';

class PlayerScreen extends StatefulWidget {
  final List<Song> songs;
  final int initialIndex;

  const PlayerScreen({
    super.key,
    required this.songs,
    required this.initialIndex,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen>
    with TickerProviderStateMixin {
  late AudioPlayer _player;
  late int _currentIndex;
  bool _isPlaying = false;
  bool _isFavorite = false;
  bool _isShuffled = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Animation controllers
  late AnimationController _rotateController;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;

  // Per-song color
  final List<List<Color>> _songColors = [
    [const Color(0xFF1DB954), const Color(0xFF191414)],
    [const Color(0xFFFF6B35), const Color(0xFF2D1A0E)],
    [const Color(0xFF7B1FA2), const Color(0xFF1A0A2E)],
    [const Color(0xFF00ACC1), const Color(0xFF00131A)],
    [const Color(0xFFFF1744), const Color(0xFF2D000A)],
    [const Color(0xFFFFD600), const Color(0xFF2D2500)],
    [const Color(0xFF00E676), const Color(0xFF002916)],
    [const Color(0xFF2979FF), const Color(0xFF00102D)],
  ];

  List<Color> get _currentColors {
    return _songColors[_currentIndex % _songColors.length];
  }

  Song get _currentSong => widget.songs[_currentIndex];

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _currentIndex = widget.initialIndex;

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _setupPlayer();
    _playSong();
  }

  void _setupPlayer() {
    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onPlayerComplete.listen((_) => _next());
    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() => _isPlaying = state == PlayerState.playing);
        if (_isPlaying) {
          _rotateController.repeat();
        } else {
          _rotateController.stop();
        }
      }
    });
  }

  Future<void> _playSong() async {
    await _player.stop();
    await _player.play(UrlSource(_currentSong.url));
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    final fav =
        await DBService.isFavorite(_currentSong.title, _currentSong.artist);
    if (mounted) setState(() => _isFavorite = fav);
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await DBService.removeFavorite(_currentSong.title, _currentSong.artist);
    } else {
      await DBService.insertFavorite(
          _currentSong.title, _currentSong.artist, _currentSong.url);
    }
    _checkFavorite();
  }

  void _next() {
    if (_isShuffled) {
      final next = Random().nextInt(widget.songs.length);
      setState(() => _currentIndex = next);
    } else if (_currentIndex < widget.songs.length - 1) {
      setState(() => _currentIndex++);
    }
    _playSong();
  }

  void _previous() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _playSong();
    }
  }

  String _formatDuration(Duration d) {
    String minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    String seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  void dispose() {
    _player.dispose();
    _rotateController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _currentColors[0];
    final bg = _currentColors[1];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bg, Colors.black],
          stops: const [0.0, 0.6],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.keyboard_arrow_down_rounded,
                color: Colors.white, size: 32),
            onPressed: () => Navigator.pop(context),
          ),
          title: Column(
            children: [
              Text(
                "NOW PLAYING",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.songs.length > 1
                    ? "Queue • ${widget.songs.length} songs"
                    : "",
                style: TextStyle(
                    color: Colors.white.withOpacity(0.4), fontSize: 11),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Rotating album art
              AnimatedBuilder(
                animation: _rotateController,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _isPlaying ? _rotateController.value * 2 * pi : 0,
                    child: child,
                  );
                },
                child: ScaleTransition(
                  scale: _scaleAnim,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withOpacity(0.3),
                          Colors.grey[900]!,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withOpacity(0.5),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                      border: Border.all(
                        color: accent.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.music_note_rounded,
                      color: accent,
                      size: 110,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Song info + favorite
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _currentSong.title,
                            key: ValueKey(_currentSong.title),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            _currentSong.artist,
                            key: ValueKey(_currentSong.artist),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _toggleFavorite,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _isFavorite
                            ? accent.withOpacity(0.2)
                            : Colors.transparent,
                      ),
                      child: Icon(
                        _isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: _isFavorite ? accent : Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Seek bar
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: accent,
                  inactiveTrackColor: Colors.white.withOpacity(0.15),
                  thumbColor: Colors.white,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 5),
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
                  overlayColor: accent.withOpacity(0.2),
                  trackHeight: 3,
                ),
                child: Slider(
                  min: 0,
                  max: _duration.inSeconds.toDouble().clamp(1, double.infinity),
                  value: _position.inSeconds.toDouble().clamp(0,
                      _duration.inSeconds.toDouble().clamp(1, double.infinity)),
                  onChanged: (value) {
                    _player.seek(Duration(seconds: value.toInt()));
                  },
                ),
              ),

              // Time labels
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(_position),
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 12),
                    ),
                    Text(
                      _formatDuration(_duration),
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.5), fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Shuffle
                  IconButton(
                    icon: Icon(
                      Icons.shuffle_rounded,
                      color:
                          _isShuffled ? accent : Colors.white.withOpacity(0.6),
                    ),
                    iconSize: 26,
                    onPressed: () => setState(() => _isShuffled = !_isShuffled),
                  ),

                  // Previous
                  IconButton(
                    icon: const Icon(Icons.skip_previous_rounded,
                        color: Colors.white),
                    iconSize: 44,
                    onPressed: _previous,
                  ),

                  // Play/Pause
                  GestureDetector(
                    onTapDown: (_) => _scaleController.forward(),
                    onTapUp: (_) {
                      _scaleController.reverse();
                      if (_isPlaying) {
                        _player.pause();
                      } else {
                        _player.resume();
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        boxShadow: [
                          BoxShadow(
                            color: accent.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.black,
                        size: 38,
                      ),
                    ),
                  ),

                  // Next
                  IconButton(
                    icon: const Icon(Icons.skip_next_rounded,
                        color: Colors.white),
                    iconSize: 44,
                    onPressed: _next,
                  ),

                  // Repeat (decorative)
                  IconButton(
                    icon: Icon(Icons.repeat_rounded,
                        color: Colors.white.withOpacity(0.6)),
                    iconSize: 26,
                    onPressed: () {},
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Volume row
              Row(
                children: [
                  Icon(Icons.volume_down_rounded,
                      color: Colors.white.withOpacity(0.5), size: 20),
                  Expanded(
                    child: SliderTheme(
                      data: SliderThemeData(
                        activeTrackColor: Colors.white.withOpacity(0.6),
                        inactiveTrackColor: Colors.white.withOpacity(0.15),
                        thumbColor: Colors.white,
                        thumbShape:
                            const RoundSliderThumbShape(enabledThumbRadius: 4),
                        trackHeight: 2,
                        overlayShape: SliderComponentShape.noOverlay,
                      ),
                      child: Slider(
                        value: 0.8,
                        onChanged: (v) {},
                      ),
                    ),
                  ),
                  Icon(Icons.volume_up_rounded,
                      color: Colors.white.withOpacity(0.5), size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
