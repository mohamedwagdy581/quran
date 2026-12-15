import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/city.dart';
import '../../domain/models/prayer_location.dart';
import '../../domain/prayer_alerts.dart';
import '../../domain/prayer_calculator.dart';
import '../../domain/repos/prayer_repo.dart';

class LocationState extends Equatable {
  const LocationState({
    this.query = '',
    this.locating = false,
    this.problem,
    this.saved,
  });

  final String query;
  final bool locating;
  final LocationProblem? problem;

  /// Set once a location was chosen; the page closes on it.
  final PrayerLocation? saved;

  List<City> get cities {
    final q = ArabicText.normalize(query.trim());
    if (q.isEmpty) return City.all;
    return City.all
        .where(
          (c) =>
              ArabicText.normalize(c.name).contains(q) ||
              ArabicText.normalize(c.country).contains(q),
        )
        .toList();
  }

  @override
  List<Object?> get props => [query, locating, problem, saved];
}

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._repo, this._gps, this._alerts)
    : super(const LocationState());

  final PrayerRepo _repo;
  final LocationService _gps;
  final PrayerAlerts _alerts;

  /// Within this distance the GPS point takes the nearby city's name and method.
  static const nearKm = 60.0;

  void search(String q) => emit(LocationState(query: q));

  Future<void> useGps() async {
    emit(LocationState(query: state.query, locating: true));
    try {
      final p = await _gps.current();
      final nearest = nearestCity(p.lat, p.lng);
      final close = nearest != null && nearest.km <= nearKm;
      final loc = PrayerLocation(
        lat: p.lat,
        lng: p.lng,
        name: close ? nearest.city.name : 'موقعك الحالي',
        fromGps: true,
      );
      await _save(loc, close ? nearest.city : null);
    } on LocationException catch (e) {
      if (!isClosed) {
        emit(LocationState(query: state.query, problem: e.problem));
      }
    }
  }

  Future<void> pick(City c) => _save(c.location, c);

  Future<void> openSettings() => _gps.openSettings();

  Future<void> _save(PrayerLocation loc, City? city) async {
    await _repo.setLocation(loc);
    // A new country usually means a different official method.
    if (city != null) {
      await _repo.setCalc(_repo.calc.copyWith(method: city.method));
    }
    await _alerts.refresh();
    if (!isClosed) emit(LocationState(saved: loc));
  }

  static ({City city, double km})? nearestCity(double lat, double lng) {
    ({City city, double km})? best;
    for (final c in City.all) {
      final km = PrayerCalculator.distanceKm(lat, lng, c.lat, c.lng);
      if (best == null || km < best.km) best = (city: c, km: km);
    }
    return best;
  }
}
