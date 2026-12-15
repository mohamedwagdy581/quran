import '../../../../core/storage/prefs_storage.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/calc_settings.dart';
import '../../domain/models/prayer_location.dart';
import '../../domain/repos/prayer_repo.dart';

class PrayerRepoImpl implements PrayerRepo {
  PrayerRepoImpl(this._storage, {required this.timeZone});

  final PrefsStorage _storage;

  /// Device time zone, used to pick a default calculation method.
  final String Function() timeZone;

  static const _locKey = 'prayer.location';
  static const _calcKey = 'prayer.calc';
  static const _adhanKey = 'prayer.adhan';

  @override
  PrayerLocation? get location => PrayerLocation.fromJson(_storage.getJson(_locKey));

  @override
  Future<void> setLocation(PrayerLocation loc) => _storage.setJson(_locKey, loc.toJson());

  /// Stored settings, or a method picked from the device time zone.
  @override
  CalcSettings get calc =>
      CalcSettings.fromJson(_storage.getJson(_calcKey)) ?? CalcSettings(method: CalcMethod.forTimeZone(timeZone()));

  @override
  Future<void> setCalc(CalcSettings s) => _storage.setJson(_calcKey, s.toJson());

  @override
  AdhanSettings get adhan => AdhanSettings.fromJson(_storage.getJson(_adhanKey));

  @override
  Future<void> setAdhan(AdhanSettings s) => _storage.setJson(_adhanKey, s.toJson());
}
