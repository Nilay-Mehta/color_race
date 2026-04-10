import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../models/song.dart';
import '../services/db_service.dart';
import '../widgets/cover_art.dart';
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

  late AnimationController _rotateController;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnim;

  final List<List<Color>> _songColors = [
    [Color(0xFF1DB954), Color(0xFF191414)],
    [Color(0xFFFF6B35), Color(0xFF2D1A0E)],
    [Color(0xFF7B1FA2), Color(0xFF1A0A2E)],
    [Color(0xFF00ACC1), Color(0xFF00131A)],
    [Color(0xFFFF1744), Color(0xFF2D000A)],
  ];

  List<Color> get _currentColors =>
      _songColors[_currentIndex % _songColors.length];

  Song get _currentSong => widget.songs[_currentIndex];

  @override
  void initState() {
    super.initState();

    _player = AudioPlayer();

    if (widget.songs.isEmpty) {
      _currentIndex = 0;
    } else {
      _currentIndex = widget.initialIndex % widget.songs.length;
    }

    _rotateController =
        AnimationController(vsync: this, duration: Duration(seconds: 8));

    _scaleController =
        AnimationController(vsync: this, duration: Duration(milliseconds: 200));

    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _setupPlayer();
    if (widget.songs.isNotEmpty) {
      _playSong();
    }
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
    try {
      await _player.stop();

      print("Playing: ${_currentSong.url}");

      if (_currentSong.url.startsWith('http://') ||
          _currentSong.url.startsWith('https://')) {
        await _player.play(UrlSource(_currentSong.url));
      } else {
        await _player.play(AssetSource(_currentSong.url.replaceFirst('assets/', '')));
      }

      _checkFavorite();
    } catch (e) {
      print("Audio Error: $e");
    }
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

  /// ✅ FIX 2: Safe next (no crash)
  void _next() {
    if (_isShuffled) {
      _currentIndex = Random().nextInt(widget.songs.length);
    } else {
      _currentIndex = (_currentIndex + 1) % widget.songs.length;
    }
    setState(() {});
    _playSong();
  }

  /// ✅ FIX 3: Safe previous
  void _previous() {
    _currentIndex =
        (_currentIndex - 1 + widget.songs.length) % widget.songs.length;
    setState(() {});
    _playSong();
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

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Text("NOW PLAYING"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SizedBox(height: 20),

            /// Album UI
            AnimatedBuilder(
              animation: _rotateController,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _isPlaying ? _rotateController.value * 2 * pi : 0,
                  child: child,
                );
              },
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.grey[900],
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.25),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CoverArt(
                    path: _currentSong.imagePath,
                    fit: BoxFit.cover,
                    radius: 20,
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            Text(
              _currentSong.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),

            Text(
              "${_currentSong.artist} • ${_currentSong.album} (${_currentSong.year})",
              style: TextStyle(color: Colors.grey),
            ),

            SizedBox(height: 20),

            /// Seek bar
            Slider(
              min: 0,
              max: _duration.inSeconds.toDouble().clamp(1, double.infinity),
              value: _position.inSeconds
                  .toDouble()
                  .clamp(0, _duration.inSeconds.toDouble().clamp(1, double.infinity)),
              onChanged: (value) {
                _player.seek(Duration(seconds: value.toInt()));
              },
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(_position),
                    style: TextStyle(color: Colors.white)),
                Text(_formatDuration(_duration),
                    style: TextStyle(color: Colors.white)),
              ],
            ),

            SizedBox(height: 20),

            /// Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: Icon(Icons.skip_previous, color: Colors.white),
                  onPressed: _previous,
                ),

                GestureDetector(
                  onTap: () {
                    if (_isPlaying) {
                      _player.pause();
                    } else {
                      _player.resume();
                    }
                  },
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: accent,
                    child: Icon(
                      _isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.black,
                    ),
                  ),
                ),

                IconButton(
                  icon: Icon(Icons.skip_next, color: Colors.white),
                  onPressed: _next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}