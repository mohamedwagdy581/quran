import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var clock = DateTime(2026, 12, 14, 10);
  Future<PrefsStorage> storage() async {
    SharedPreferences.setMockInitialValues({});
    return PrefsStorage.create();
  }

  test('last read is saved and read back', () async {
    final s = await storage();
    final repo = ReadingProgressRepoImpl(s, now: () => clock);
    expect(repo.getLastRead(), isNull);
    await repo.saveLastRead(const AyahRef(18, 10), page: 294);
    final again = ReadingProgressRepoImpl(s).getLastRead()!;
    expect(again.ref, const AyahRef(18, 10));
    expect(again.page, 294);
    expect(again.at, clock);
  });

  test('bookmarks toggle, newest first, survive a new instance', () async {
    final s = await storage();
    final repo = ReadingProgressRepoImpl(s, now: () => clock);
    expect(await repo.toggleBookmark(const AyahRef(1, 5)), isTrue);
    clock = clock.add(const Duration(minutes: 1));
    await repo.toggleBookmark(const AyahRef(112, 1));
    expect(repo.getBookmarks().map((b) => b.ref), [const AyahRef(112, 1), const AyahRef(1, 5)]);

    expect(await repo.toggleBookmark(const AyahRef(1, 5)), isFalse);
    final fresh = ReadingProgressRepoImpl(s);
    expect(fresh.isBookmarked(const AyahRef(1, 5)), isFalse);
    expect(fresh.isBookmarked(const AyahRef(112, 1)), isTrue);
  });

  test('corrupt stored data is ignored', () async {
    SharedPreferences.setMockInitialValues({'quran.bookmarks': '{oops', 'quran.last_read': '[1]'});
    final repo = ReadingProgressRepoImpl(await PrefsStorage.create());
    expect(repo.getBookmarks(), isEmpty);
    expect(repo.getLastRead(), isNull);
  });
}
