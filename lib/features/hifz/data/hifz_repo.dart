import '../../../core/storage/prefs_storage.dart';
import '../../quran/domain/models/ayah_ref.dart';

/// Ayahs the user marked to review.
class HifzRepo {
  HifzRepo(this._storage);

  final PrefsStorage _storage;
  static const _key = 'hifz.mistakes';

  Set<AyahRef> mistakes() {
    final json = _storage.getJson(_key);
    return {if (json is List) for (final j in json) ?AyahRef.fromJson(j)};
  }

  Future<void> saveMistakes(Set<AyahRef> refs) => _storage.setJson(_key, [for (final r in refs) r.toJson()]);
}
