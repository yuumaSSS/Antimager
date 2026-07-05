import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// Resolves the device's whereabouts to a coarse human-readable place
/// ("Bandung, Jawa Barat, Indonesia") for the meal-plan prompt.
///
/// Best-effort by design: any denial or failure (services off, permission
/// denied, offline geocoder, timeout) yields null and the caller generates
/// without location — turning the option on must never break generation.
/// Uses the platform geocoder (free), not a billed API.
class GeoLocalityResolver {
  const GeoLocalityResolver();

  Future<String?> resolve() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final position = await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition()
              .timeout(const Duration(seconds: 15));

      final places = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (places.isEmpty) return null;
      final p = places.first;
      final parts = <String>{
        for (final part in [p.locality, p.administrativeArea, p.country])
          if (part != null && part.trim().isNotEmpty) part.trim(),
      };
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }
}
