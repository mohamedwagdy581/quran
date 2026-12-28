import '../../../core/storage/prefs_storage.dart';
import '../domain/fasting_planner.dart';
import '../domain/seasonal_settings.dart';

class SeasonalRepo {
  SeasonalRepo(this._storage);

  final PrefsStorage _storage;
  static const _key = 'seasonal.settings';

  /// Where 1.0.4 and earlier kept the Monday/Thursday reminder.
  static const _oldKey = 'reminders.fasting';

  SeasonalSettings load() {
    final j = _storage.getJson(_key);
    if (j is Map) return SeasonalSettings.fromJson(j);
    final old = _storage.getJson(_oldKey);
    if (old is! Map) return const SeasonalSettings();
    return SeasonalSettings.fromJson({
      'h': old['h'],
      'm': old['m'],
      'fasting': [if (old['on'] == true) FastingKind.mondayThursday.name],
    });
  }

  Future<void> save(SeasonalSettings s) => _storage.setJson(_key, s.toJson());
}
