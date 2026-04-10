class Song {
  final String title;
  final String artist;
  final String url;
  final String imagePath;
  final String album;
  final int year;
  final int? accentColor;

  const Song({
    required this.title,
    required this.artist,
    required this.url,
    required this.imagePath,
    required this.album,
    required this.year,
    this.accentColor,
  });
}

// Free sample songs (public domain / creative commons audio URLs)
const List<Song> allSongs = [
  Song(
    title: "Acoustic Soul",
    artist: "Indie Acoustic",
    url: "assets/audio/acoustic_soul.mp3",
    imagePath: "assets/images/albums/album_1.jpg",
    album: "Warm Strings",
    year: 2024,
    accentColor: 0xFF1DB954,
  ),
  Song(
    title: "Sunset Letters",
    artist: "Indie Acoustic",
    url: "assets/audio/sunset_letters.mp3",
    imagePath: "assets/images/albums/album_2.jpg",
    album: "Letters & Light",
    year: 2024,
    accentColor: 0xFF4DD0E1,
  ),
  Song(
    title: "Heartline",
    artist: "Indie Acoustic",
    url: "assets/audio/heartline.mp3",
    imagePath: "assets/images/albums/album_3.jpg",
    album: "City Serenade",
    year: 2023,
    accentColor: 0xFFFFB74D,
  ),
  Song(
    title: "City Rain",
    artist: "Indie Acoustic",
    url: "assets/audio/city_rain.mp3",
    imagePath: "assets/images/albums/album_4.jpg",
    album: "Night Stories",
    year: 2023,
    accentColor: 0xFFBA68C8,
  ),
  Song(
    title: "Golden Light",
    artist: "Indie Acoustic",
    url: "assets/audio/golden_light.mp3",
    imagePath: "assets/images/albums/album_5.jpg",
    album: "After Hours",
    year: 2025,
    accentColor: 0xFFEF5350,
  ),
];

const Map<String, String> playlistImages = {
  "Top Hits": "assets/images/playlists/top_hits.jpg",
  "Chill Vibes": "assets/images/playlists/chill_vibes.jpg",
  "Workout Mix": "assets/images/playlists/workout_mix.jpg",
  "Focus Flow": "assets/images/playlists/focus_flow.jpg",
};

const Map<String, String> playlistSubtitles = {
  "Top Hits": "Charts that are trending now",
  "Chill Vibes": "Slow beats for evening sessions",
  "Workout Mix": "High energy tracks for training",
  "Focus Flow": "Calm momentum for deep work",
};

const Map<String, int> playlistMoodColors = {
  "Top Hits": 0xFFFF7043,
  "Chill Vibes": 0xFF5C6BC0,
  "Workout Mix": 0xFFFF8A65,
  "Focus Flow": 0xFF26A69A,
};

// Playlists mapped to songs
const Map<String, List<int>> playlistSongs = {
  "Top Hits": [0, 1, 4, 2],
  "Chill Vibes": [0, 2, 3, 1],
  "Workout Mix": [4, 3, 2, 1],
  "Focus Flow": [2, 3, 1, 0],
};
