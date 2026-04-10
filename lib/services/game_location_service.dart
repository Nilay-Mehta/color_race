import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class GameLocationService {
  static Future<String?> getCity() async {
    try {
      final hasPermission = await _ensurePermission();
      if (!hasPermission) return null;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );
      final places = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (places.isEmpty) return null;
      return places.first.locality ??
          places.first.subAdministrativeArea ??
          places.first.administrativeArea;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _ensurePermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }
}
