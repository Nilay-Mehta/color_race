import 'package:http/http.dart' as http;
import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class LocationService {
  static Future<String?> getCity() async {
    try {
      // Use browser's built-in geolocation
      final position = await _getBrowserPosition();
      if (position == null) return null;

      final lat = position['lat'];
      final lon = position['lon'];

      // Reverse geocode using OpenStreetMap Nominatim (free, no API key)
      final response = await http.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lon&format=json',
        ),
        headers: {'User-Agent': 'SpotifyCloneApp/1.0'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'];

        // Try to get the most specific location name available
        final city = address['city'] ??
            address['town'] ??
            address['village'] ??
            address['county'] ??
            address['state'] ??
            'your location';

        return city;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<Map<String, double>?> _getBrowserPosition() async {
    try {
      final completer = _PositionCompleter();
      html.window.navigator.geolocation.getCurrentPosition().then((position) {
        completer.complete({
          'lat': position.coords!.latitude!.toDouble(),
          'lon': position.coords!.longitude!.toDouble(),
        });
      }).catchError((e) {
        completer.complete(null);
      });
      return await completer.future;
    } catch (e) {
      return null;
    }
  }
}

// Simple completer helper
class _PositionCompleter {
  Map<String, double>? _result;
  bool _completed = false;
  final List<Function> _callbacks = [];

  void complete(Map<String, double>? result) {
    _result = result;
    _completed = true;
    for (final cb in _callbacks) {
      cb(_result);
    }
  }

  Future<Map<String, double>?> get future async {
    if (_completed) return _result;
    await Future.delayed(const Duration(milliseconds: 100));
    int attempts = 0;
    while (!_completed && attempts < 100) {
      await Future.delayed(const Duration(milliseconds: 100));
      attempts++;
    }
    return _result;
  }
}
