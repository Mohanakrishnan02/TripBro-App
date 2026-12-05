import 'package:geolocator/geolocator.dart';

import '../data/catalog.dart';
import '../models/models.dart';

/// Resolves the nearest TripBro origin/destination city from GPS.
class LocationService {
  static Future<String?> ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return 'Turn on location services to see places near you.';

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return 'Location permission denied. You can still browse all places.';
    }
    if (permission == LocationPermission.deniedForever) {
      return 'Location is blocked. Enable it in Settings to use “near me”.';
    }
    return null;
  }

  static Future<City?> nearestCity() async {
    final err = await ensurePermission();
    if (err != null) return null;

    Position? pos = await Geolocator.getLastKnownPosition();
    pos ??= await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 12),
      ),
    );

    final here = City('Here', '', pos.latitude, pos.longitude);
    final pool = <City>[...Catalog.origins, ...Catalog.destinations.map((d) => d.city)];
    City? best;
    var bestKm = double.infinity;
    for (final c in pool) {
      final km = City.distanceKm(here, c);
      if (km < bestKm) {
        bestKm = km;
        best = c;
      }
    }
    return best;
  }

  static List<Destination> destinationsNear(City from, {TripScope? scope, bool openToAll = false}) {
    var list = [...Catalog.destinations];
    if (!openToAll && scope != null) {
      list = list.where((d) => d.scope == scope).toList();
    }
    list.sort((a, b) => City.distanceKm(from, a.city).compareTo(City.distanceKm(from, b.city)));
    return list;
  }
}
