import 'package:flutter/material.dart';
import '../models/song.dart';
import '../widgets/playlist_card.dart';
import '../widgets/cover_art.dart';
import '../services/location_service.dart';
import 'playlist_screen.dart';
import 'favorites_screen.dart';
import 'rss_screen.dart';
import 'login_screen.dart';
import 'player_screen.dart';
import 'stats_screen.dart';
import 'visualizer_screen.dart';
import 'chatbot_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = "";
  String? _city;
  bool _loadingLocation = true;

  final List<String> playlists = [
    "Top Hits",
    "Chill Vibes",
    "Workout Mix",
    "Focus Flow",
  ];

  String _playlistImage(String name) =>
      playlistImages[name] ?? "assets/images/playlists/top_hits.jpg";
  String _playlistSubtitle(String name) =>
      playlistSubtitles[name] ?? "Fresh picks for you";
  Color _playlistMood(String name) =>
      Color(playlistMoodColors[name] ?? 0xFF1DB954);

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    final city = await LocationService.getCity();
    if (mounted) {
      setState(() {
        _city = city;
        _loadingLocation = false;
      });
    }
  }

  // Time-based greeting
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning ☀️";
    if (hour < 17) return "Good Afternoon 🎵";
    if (hour < 21) return "Good Evening 🌆";
    return "Good Night 🌙";
  }

  // Time-based suggested playlist
  String get _suggestedPlaylist {
    final hour = DateTime.now().hour;
    if (hour < 9) return "Focus Flow";
    if (hour < 12) return "Workout Mix";
    if (hour < 17) return "Top Hits";
    if (hour < 21) return "Chill Vibes";
    return "Chill Vibes";
  }

  List<Song> get _filteredSongs {
    if (_searchQuery.isEmpty) return allSongs;
    return allSongs
        .where((s) =>
            s.title.toLowerCase().contains(_searchQuery) ||
            s.artist.toLowerCase().contains(_searchQuery))
        .toList();
  }

  Widget _buildLocationBadge() {
    if (_loadingLocation) {
      return Row(
        children: [
          const SizedBox(
            width: 10,
            height: 10,
            child: CircularProgressIndicator(
              color: Color(0xFF1DB954),
              strokeWidth: 1.5,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            "Detecting location...",
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
        ],
      );
    }

    if (_city == null) {
      return Row(
        children: [
          Icon(Icons.location_off_rounded, color: Colors.grey[700], size: 14),
          const SizedBox(width: 6),
          Text(
            "Location unavailable",
            style: TextStyle(color: Colors.grey[700], fontSize: 12),
          ),
        ],
      );
    }

    return Row(
      children: [
        const Icon(Icons.location_on_rounded,
            color: Color(0xFF1DB954), size: 14),
        const SizedBox(width: 4),
        Text(
          "$_city • Listening now",
          style: const TextStyle(
            color: Color(0xFF1DB954),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          // Greeting
          Text(
            _greeting,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),

          // Location badge
          _buildLocationBadge(),

          const SizedBox(height: 4),
          Text(
            "What do you want to listen to?",
            style: TextStyle(color: Colors.grey[500], fontSize: 14),
          ),

          const SizedBox(height: 24),

          // Suggested playlist banner
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              _fadeRoute(PlaylistScreen(playlistName: _suggestedPlaylist)),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1DB954), Color(0xFF191414)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1DB954).withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CoverArt(
                    path: _playlistImage(_suggestedPlaylist),
                    width: 52,
                    height: 52,
                    radius: 12,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _city != null
                              ? "Perfect for $_city right now"
                              : "Suggested for now",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _suggestedPlaylist,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _playlistSubtitle(_suggestedPlaylist),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_circle_fill_rounded,
                      color: Colors.white, size: 40),
                ],
              ),
            ),
          ),

          const SizedBox(height: 28),

          // Playlists section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Your Playlists",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                "${playlists.length} playlists",
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 14),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: playlists.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.85,
            ),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  _fadeRoute(PlaylistScreen(playlistName: playlists[index])),
                ),
                child: PlaylistCard(
                  title: playlists[index],
                  imagePath: _playlistImage(playlists[index]),
                  subtitle: _playlistSubtitle(playlists[index]),
                  moodColor: _playlistMood(playlists[index]),
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          // Quick Play
          const Text(
            "Quick Play",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: allSongs.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    _fadeRoute(PlayerScreen(
                      songs: allSongs,
                      initialIndex: index,
                    )),
                  ),
                  child: Container(
                    width: 190,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF121212),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[800]!, width: 0.5),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CoverArt(
                          path: allSongs[index].imagePath,
                          width: 56,
                          height: 56,
                          radius: 8,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                allSongs[index].title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                allSongs[index].artist,
                                style:
                                    TextStyle(color: Colors.grey[500], fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 28),

          // Explore section
          const Text(
            "Explore",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _buildExploreCard(
                  icon: Icons.analytics_rounded,
                  label: "Listening Stats",
                  color: const Color(0xFF7B1FA2),
                  onTap: () =>
                      Navigator.push(context, _fadeRoute(const StatsScreen())),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildExploreCard(
                  icon: Icons.equalizer_rounded,
                  label: "Visualizer",
                  color: const Color(0xFF00ACC1),
                  onTap: () => Navigator.push(
                      context, _fadeRoute(const VisualizerScreen())),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildExploreCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Search",
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[800]!, width: 0.5),
            ),
            child: TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Songs, artists...",
                hintStyle: TextStyle(color: Colors.grey[600]),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: Color(0xFF1DB954)),
                border: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onChanged: (query) {
                setState(() => _searchQuery = query.toLowerCase());
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? "${allSongs.length} songs available"
                : "${_filteredSongs.length} results",
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _filteredSongs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            color: Colors.grey[700], size: 60),
                        const SizedBox(height: 12),
                        Text("No results for \"$_searchQuery\"",
                            style: TextStyle(color: Colors.grey[600])),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredSongs.length,
                    itemBuilder: (context, index) {
                      final song = _filteredSongs[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        leading: CoverArt(
                          path: song.imagePath,
                          width: 48,
                          height: 48,
                          radius: 8,
                        ),
                        title: Text(song.title,
                            style: const TextStyle(color: Colors.white)),
                        subtitle: Text(
                          "${song.artist} • ${song.album} (${song.year})",
                          style: TextStyle(color: Colors.grey[500]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.play_circle_fill_rounded,
                            color: Color(0xFF1DB954), size: 32),
                        onTap: () {
                          final songIndex = allSongs.indexOf(song);
                          Navigator.push(
                            context,
                            _fadeRoute(PlayerScreen(
                              songs: allSongs,
                              initialIndex: songIndex >= 0 ? songIndex : 0,
                            )),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLibrary() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Your Library",
            style: TextStyle(
                color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          _buildLibraryTile(
            imagePath: allSongs[0].imagePath,
            title: "Liked Songs",
            subtitle: "Your saved songs",
            color: const Color(0xFF7B1FA2),
            onTap: () => Navigator.push(context, _fadeRoute(const FavoritesScreen())),
          ),
          _buildLibraryTile(
            imagePath: "assets/images/playlists/top_hits.jpg",
            title: "Live Radio",
            subtitle: "Indian stations • Live",
            color: const Color(0xFFE65100),
            onTap: () => Navigator.push(context, _fadeRoute(const RSSScreen())),
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            "PLAYLISTS",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...playlists.map((name) => _buildLibraryTile(
                imagePath: _playlistImage(name),
                title: name,
                subtitle: "4 songs",
                color: const Color(0xFF1DB954),
                onTap: () => Navigator.push(
                    context, _fadeRoute(PlaylistScreen(playlistName: name))),
              )),
        ],
      ),
    );
  }

  Widget _buildLibraryTile({
    required String imagePath,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: Container(
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.35), width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: CoverArt(
          path: imagePath,
          width: 48,
          height: 48,
          radius: 10,
        ),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: onTap,
    );
  }

  PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodies = [_buildHome(), _buildSearch(), _buildLibrary()];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF1DB954),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_note_rounded,
                  color: Colors.black, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              "Spotify",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded,
                color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF121212),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1DB954), Color(0xFF191414)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Spotify Clone",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Your Music. Your Mood.",
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                        fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            _drawerItem(Icons.home_rounded, "Home", () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 0);
            }),
            _drawerItem(Icons.favorite_rounded, "Liked Songs", () {
              Navigator.pop(context);
              Navigator.push(context, _fadeRoute(const FavoritesScreen()));
            }),
            _drawerItem(Icons.radio_rounded, "Live Radio", () {
              Navigator.pop(context);
              Navigator.push(context, _fadeRoute(const RSSScreen()));
            }),
            _drawerItem(Icons.analytics_rounded, "Listening Stats", () {
              Navigator.pop(context);
              Navigator.push(context, _fadeRoute(const StatsScreen()));
            }),
            _drawerItem(Icons.smart_toy_rounded, "Music Assistant", () {
              Navigator.pop(context);
              Navigator.push(context, _fadeRoute(const ChatbotScreen()));
            }),
            _drawerItem(Icons.equalizer_rounded, "Visualizer", () {
              Navigator.pop(context);
              Navigator.push(context, _fadeRoute(const VisualizerScreen()));
            }),
            const Divider(color: Colors.grey),
            _drawerItem(Icons.logout_rounded, "Logout", () {
              Navigator.pushAndRemoveUntil(
                context,
                _fadeRoute(const LoginScreen()),
                (route) => false,
              );
            }, color: Colors.redAccent),
          ],
        ),
      ),
      body: bodies[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121212),
          border: Border(
            top: BorderSide(color: Colors.grey[900]!, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: const Color(0xFF1DB954),
          unselectedItemColor: Colors.grey[600],
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              activeIcon: Icon(Icons.search_rounded),
              label: "Search",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.library_music_outlined),
              activeIcon: Icon(Icons.library_music_rounded),
              label: "Library",
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap,
      {Color color = Colors.white}) {
    return ListTile(
      leading: Icon(icon, color: color, size: 22),
      title: Text(title, style: TextStyle(color: color, fontSize: 15)),
      onTap: onTap,
      horizontalTitleGap: 12,
    );
  }
}
