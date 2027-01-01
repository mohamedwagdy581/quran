import '../../../core/storage/prefs_storage.dart';
import '../domain/khatma_plan.dart';
import '../domain/wird_nudge.dart';

class KhatmaRepo {
  KhatmaRepo(this._storage);

  final PrefsStorage _storage;
  static const _key = 'khatma.plan';
  static const _countKey = 'khatma.completed';
  static const _nudgeKey = 'khatma.nudge';

  KhatmaPlan? load() => KhatmaPlan.fromJson(_storage.getJson(_key));

  Future<void> save(KhatmaPlan plan) => _storage.setJson(_key, plan.toJson());

  Future<void> clear() => _storage.remove(_key);

  WirdNudge get nudge => WirdNudge.fromJson(_storage.getJson(_nudgeKey));

  Future<void> saveNudge(WirdNudge nudge) => _storage.setJson(_nudgeKey, nudge.toJson());

  /// Number of khatmas finished so far.
  int get completedCount => _storage.getInt(_countKey) ?? 0;

  Future<void> addCompleted() => _storage.setInt(_countKey, completedCount + 1);
}
