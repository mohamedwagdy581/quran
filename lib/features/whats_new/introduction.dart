import '../../core/routing/app_routes.dart';
import '../../core/storage/prefs_storage.dart';
import 'release.dart';

/// Decides what to open by itself on launch: the guide the first time the app
/// runs, and the additions once after each update.
class Introduction {
  /// Must be created before anything is saved, to know a first run.
  Introduction(this._storage) : _firstRun = _storage.isEmpty;

  static const _key = 'whats_new.seen';

  final PrefsStorage _storage;
  final bool _firstRun;

  /// The page to open, or null. Each one is given only once.
  Future<String?> next() async {
    if (_storage.getString(_key) == Release.latest.version) return null;
    await _storage.setString(_key, Release.latest.version);
    return _firstRun ? AppRoutes.welcome : AppRoutes.whatsNew;
  }
}
