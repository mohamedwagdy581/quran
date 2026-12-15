import 'package:geolocator/geolocator.dart';

import '../../domain/repos/prayer_repo.dart';

class GpsLocationService implements LocationService {
  @override
  Future<({double lat, double lng})> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) throw const LocationException(LocationProblem.serviceOff);
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.deniedForever) throw const LocationException(LocationProblem.deniedForever);
    if (perm == LocationPermission.denied) throw const LocationException(LocationProblem.denied);
    try {
      // City-level accuracy is plenty for prayer times and saves battery.
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)),
      );
      return (lat: p.latitude, lng: p.longitude);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return (lat: last.latitude, lng: last.longitude);
      throw const LocationException(LocationProblem.failed);
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
