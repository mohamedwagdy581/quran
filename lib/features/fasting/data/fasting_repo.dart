import '../../../core/storage/prefs_storage.dart';
import '../domain/fasting_log.dart';

class FastingRepo {
  FastingRepo(this._storage);

  final PrefsStorage _storage;
  static const _key = 'fasting.log';

  FastingLog load() => FastingLog.fromJson(_storage.getJson(_key));

  Future<void> save(FastingLog log) => _storage.setJson(_key, log.toJson());
}
