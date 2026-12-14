import '../models/ayah_ref.dart';
import '../models/bookmark.dart';
import '../models/last_read.dart';

/// Bookmarks and the automatically saved last-read position.
abstract class ReadingProgressRepo {
  LastRead? getLastRead();

  Future<void> saveLastRead(AyahRef ref, {required int page});

  /// Newest first.
  List<Bookmark> getBookmarks();

  bool isBookmarked(AyahRef ref);

  /// Returns true if the ayah is bookmarked after the call.
  Future<bool> toggleBookmark(AyahRef ref);

  Future<void> removeBookmark(AyahRef ref);
}
