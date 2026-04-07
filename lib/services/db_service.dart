import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class DBService {
  // ---- User Authentication ----

  static Future<bool> registerUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users') ?? '{}';
    final Map<String, dynamic> users = json.decode(usersJson);

    if (users.containsKey(username)) return false; // username taken

    users[username] = password;
    await prefs.setString('users', json.encode(users));
    return true;
  }

  static Future<bool> loginUser(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getString('users') ?? '{}';
    final Map<String, dynamic> users = json.decode(usersJson);

    return users[username] == password;
  }

  // ---- Favorites ----

  static Future<bool> insertFavorite(
      String title, String artist, String url) async {
    final prefs = await SharedPreferences.getInstance();
    final favsJson = prefs.getString('favorites') ?? '{}';
    final Map<String, dynamic> favs = json.decode(favsJson);

    final key = "${title}_$artist";
    if (favs.containsKey(key)) return false;

    favs[key] = {'title': title, 'artist': artist, 'url': url};
    await prefs.setString('favorites', json.encode(favs));
    return true;
  }

  static Future<void> removeFavorite(String title, String artist) async {
    final prefs = await SharedPreferences.getInstance();
    final favsJson = prefs.getString('favorites') ?? '{}';
    final Map<String, dynamic> favs = json.decode(favsJson);

    favs.remove("${title}_$artist");
    await prefs.setString('favorites', json.encode(favs));
  }

  static Future<bool> isFavorite(String title, String artist) async {
    final prefs = await SharedPreferences.getInstance();
    final favsJson = prefs.getString('favorites') ?? '{}';
    final Map<String, dynamic> favs = json.decode(favsJson);

    return favs.containsKey("${title}_$artist");
  }

  static Future<List<Map<String, dynamic>>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favsJson = prefs.getString('favorites') ?? '{}';
    final Map<String, dynamic> favs = json.decode(favsJson);

    return favs.values.map((f) => Map<String, dynamic>.from(f)).toList();
  }
}
