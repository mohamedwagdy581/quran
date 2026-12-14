import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/utils/load_status.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:quran/features/quran/view/cubit/reader_cubit.dart';
import 'package:quran/features/quran/view/cubit/search_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late ReadingProgressRepoImpl progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    progress = ReadingProgressRepoImpl(await PrefsStorage.create());
  });

  test('opens a surah focused on an ayah, on that ayah\'s page', () async {
    final cubit = ReaderCubit(quran, progress);
    await cubit.load(2, ayah: 255);
    expect(cubit.state.status, LoadStatus.success);
    expect(cubit.state.surah!.number, 2);
    expect(cubit.state.focus, const AyahRef(2, 255));
    expect(cubit.state.page, 42);
    expect(cubit.state.basmala, isNotEmpty);
  });

  test('out-of-range ayah is clamped', () async {
    final cubit = ReaderCubit(quran, progress);
    await cubit.load(1, ayah: 99);
    expect(cubit.state.focus, const AyahRef(1, 7));
  });

  test('tapping an ayah saves last read at once', () async {
    final cubit = ReaderCubit(quran, progress);
    await cubit.load(18);
    cubit.select(cubit.state.ayahs[9]);
    await Future<void>.delayed(Duration.zero);
    expect(progress.getLastRead()!.ref, const AyahRef(18, 10));
  });

  test('scrolling saves last read after a short pause', () async {
    final cubit = ReaderCubit(quran, progress, saveDelay: const Duration(milliseconds: 10));
    await cubit.load(36);
    cubit.onVisibleAyah(cubit.state.ayahs[20]);
    expect(progress.getLastRead(), isNull);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(progress.getLastRead()!.ref, const AyahRef(36, 21));
  });

  test('turning a mushaf page into a new surah loads that surah', () async {
    final cubit = ReaderCubit(quran, progress, saveDelay: Duration.zero);
    await cubit.load(1);
    await cubit.onPageChanged(2);
    expect(cubit.state.surah!.number, 2);
    expect(cubit.state.ayahs, hasLength(286));
    expect(cubit.state.anchor, const AyahRef(2, 1));
  });

  test('bookmark toggle updates state and storage', () async {
    final cubit = ReaderCubit(quran, progress);
    await cubit.load(112);
    expect(await cubit.toggleBookmark(const AyahRef(112, 1)), isTrue);
    expect(cubit.state.bookmarks, contains(const AyahRef(112, 1)));
    expect(progress.isBookmarked(const AyahRef(112, 1)), isTrue);
    expect(await cubit.toggleBookmark(const AyahRef(112, 1)), isFalse);
    expect(cubit.state.bookmarks, isEmpty);
  });

  test('search finds surah names and ayahs', () async {
    final cubit = SearchCubit(quran, debounce: Duration.zero);
    cubit.onQuery('الكهف');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(cubit.state.surahs.map((s) => s.number), contains(18));
    expect(cubit.state.ayahs, isNotEmpty);
  });
}
