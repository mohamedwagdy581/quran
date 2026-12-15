import 'package:equatable/equatable.dart';

/// Where prayer times are calculated for.
class PrayerLocation extends Equatable {
  const PrayerLocation({required this.lat, required this.lng, required this.name, this.fromGps = false});

  final double lat, lng;
  final String name;

  /// Found by GPS (true) or picked from the city list (false).
  final bool fromGps;

  Map<String, Object> toJson() => {'lat': lat, 'lng': lng, 'name': name, 'gps': fromGps};

  static PrayerLocation? fromJson(Object? j) {
    if (j is! Map) return null;
    final lat = j['lat'], lng = j['lng'], name = j['name'];
    if (lat is! num || lng is! num || name is! String) return null;
    return PrayerLocation(lat: lat.toDouble(), lng: lng.toDouble(), name: name, fromGps: j['gps'] == true);
  }

  @override
  List<Object?> get props => [lat, lng, name, fromGps];
}
