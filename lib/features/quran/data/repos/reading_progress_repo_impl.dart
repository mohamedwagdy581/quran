import '../../../../core/storage/prefs_storage.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/bookmark.dart';
import '../../domain/models/last_read.dart';
import '../../domain/repos/reading_progress_repo.dart';

class ReadingProgressRepoImpl implements ReadingProgressRepo {
  ReadingProgressRepoImpl(this._storage, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final PrefsStorage _storage;
  final DateTime Function() _now;

  static const _kLastRead = 'quran.last_read';
  static const _kBookmarks = 'quran.bookmarks';

  List<Bookmark>? _bookmarks;

  @override
  LastRead? getLastRead() => LastRead.fromJson(_storage.getJson(_kLastRead));

  @override
  Future<void> saveLastRead(AyahRef ref, {required int page}) =>
      _storage.setJson(_kLastRead, LastRead(ref: ref, page: page, at: _now()).toJson());

  @override
  List<Bookmark> getBookmarks() {
    if (_bookmarks != null) return _bookmarks!;
    final raw = _storage.getJson(_kBookmarks);
    final list = [
      if (raw is List)
        for (final item in raw) ?Bookmark.fromJson(item),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return _bookmarks = list;
  }

  @override
  bool isBookmarked(AyahRef ref) => getBookmarks().any((b) => b.ref == ref);

  @override
  Future<bool> toggleBookmark(AyahRef ref) async {
    if (isBookmarked(ref)) {
      await removeBookmark(ref);
      return false;
    }
    await _save([Bookmark(ref: ref, createdAt: _now()), ...getBookmarks()]);
    return true;
  }

  @override
  Future<void> removeBookmark(AyahRef ref) =>
      _save(getBookmarks().where((b) => b.ref != ref).toList());

  Future<void> _save(List<Bookmark> list) {
    _bookmarks = list;
    return _storage.setJson(_kBookmarks, [for (final b in list) b.toJson()]);
  }
}
