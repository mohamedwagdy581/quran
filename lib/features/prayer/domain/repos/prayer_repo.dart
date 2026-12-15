import '../models/adhan_settings.dart';
import '../models/calc_settings.dart';
import '../models/prayer_location.dart';

/// Why the device location could not be read.
enum LocationProblem { serviceOff, denied, deniedForever, failed }

class LocationException implements Exception {
  const LocationException(this.problem);
  final LocationProblem problem;
}

/// Reads the device position.
abstract interface class LocationService {
  /// Throws [LocationException].
  Future<({double lat, double lng})> current();

  /// Opens the OS settings page for this app (after "denied forever").
  Future<void> openSettings();
}

/// Stored prayer preferences.
abstract interface class PrayerRepo {
  PrayerLocation? get location;
  Future<void> setLocation(PrayerLocation loc);

  CalcSettings get calc;
  Future<void> setCalc(CalcSettings s);

  AdhanSettings get adhan;
  Future<void> setAdhan(AdhanSettings s);
}
