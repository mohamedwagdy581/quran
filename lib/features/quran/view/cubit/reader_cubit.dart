import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/mushaf_line.dart';
import '../../domain/models/tajweed.dart';
import '../../domain/repos/quran_repo.dart';
import '../../domain/repos/reading_progress_repo.dart';
import 'reader_state.dart';

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit(
    this._quran,
    this._progress, {
    this.saveDelay = const Duration(milliseconds: 800),
  }) : super(const ReaderState());

  final QuranRepo _quran;
  final ReadingProgressRepo _progress;
  final Duration saveDelay;

  final _pages = <int, List<Ayah>>{};
  final _lines = <int, List<MushafLine>>{};
  Timer? _saveTimer;

  Future<void> load(int surahNumber, {int? ayah}) async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final surahs = await _quran.getSurahs();
      final number = surahNumber.clamp(1, surahs.length);
      final ayahs = await _quran.getSurahAyahs(number);
      final focus = ayah == null ? null : AyahRef(number, ayah.clamp(1, ayahs.length));
      if (isClosed) return;
      emit(state.copyWith(
        status: LoadStatus.success,
        surahs: surahs,
        surah: surahs[number - 1],
        ayahs: ayahs,
        basmala: await _quran.basmalaText(),
        focus: focus,
        anchor: focus ?? AyahRef(number, 1),
        page: focus == null ? ayahs.first.page : ayahs[focus.ayah - 1].page,
        bookmarks: {for (final b in _progress.getBookmarks()) b.ref},
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  /// Opens at the first ayah of Mushaf [page], without highlighting it.
  Future<void> loadPage(int page) async {
    final ayahs = await pageAyahs(page.clamp(1, QuranRepo.pageCount));
    if (ayahs.isEmpty) return load(1);
    final first = ayahs.first;
    await load(first.surahNumber, ayah: first.number);
    if (isClosed || state.status != LoadStatus.success) return;
    emit(ReaderState(
      status: state.status,
      surahs: state.surahs,
      surah: state.surah,
      ayahs: state.ayahs,
      basmala: state.basmala,
      anchor: first.ref,
      page: first.page,
      bookmarks: state.bookmarks,
      jumps: state.jumps,
    ));
  }

  /// Moves the open reader to the top of [page].
  Future<void> goToPage(int page) => _jump(loadPage(page));

  /// Moves the open reader to one ayah (the start of a juz).
  Future<void> goToAyah(AyahRef ref) => _jump(load(ref.surah, ayah: ref.ayah));

  Future<void> _jump(Future<void> loading) async {
    // A position waiting to be saved belongs to the place being left.
    _saveTimer?.cancel();
    await loading;
    final anchor = state.anchor;
    if (isClosed || state.status != LoadStatus.success || anchor == null) return;
    emit(state.copyWith(jumps: state.jumps + 1));
    _scheduleSave(anchor, state.page);
  }

  /// Ayahs of one Mushaf page, cached.
  Future<List<Ayah>> pageAyahs(int page) async =>
      _pages[page] ??= await _quran.getPageAyahs(page);

  /// The same page in the lines of the print, cached.
  Future<List<MushafLine>> pageLines(int page) async =>
      _lines[page] ??= await _quran.getPageLines(page);

  Future<Map<int, List<TajweedRun>>> pageTajweed(int page) => _quran.getPageTajweed(page);

  /// Mushaf page that holds [ref], or null if it does not exist.
  Future<int?> pageOf(AyahRef ref) async => (await _quran.getAyah(ref.surah, ref.ayah))?.page;

  /// Mushaf mode: the user swiped to [page].
  Future<void> onPageChanged(int page) async {
    final ayahs = await pageAyahs(page);
    if (ayahs.isEmpty || isClosed) return;
    final first = ayahs.first;
    final changed = first.surahNumber != state.surah?.number;
    emit(state.copyWith(
      page: page,
      anchor: first.ref,
      surah: state.surahs[first.surahNumber - 1],
      ayahs: changed ? await _quran.getSurahAyahs(first.surahNumber) : null,
    ));
    _scheduleSave(first.ref, page);
  }

  /// Verses mode: [ayah] is the first one visible on screen.
  void onVisibleAyah(Ayah ayah) {
    if (state.anchor != ayah.ref) emit(state.copyWith(page: ayah.page, anchor: ayah.ref));
    _scheduleSave(ayah.ref, ayah.page);
  }

  /// The user tapped an ayah: it becomes the last read position right away.
  void select(Ayah ayah) {
    emit(state.copyWith(focus: ayah.ref, anchor: ayah.ref, page: ayah.page));
    _saveTimer?.cancel();
    _progress.saveLastRead(ayah.ref, page: ayah.page);
  }

  Future<bool> toggleBookmark(AyahRef ref) async {
    final added = await _progress.toggleBookmark(ref);
    final next = {...state.bookmarks};
    added ? next.add(ref) : next.remove(ref);
    emit(state.copyWith(bookmarks: next));
    return added;
  }

  void _scheduleSave(AyahRef ref, int page) {
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDelay, () => _progress.saveLastRead(ref, page: page));
  }

  @override
  Future<void> close() {
    _saveTimer?.cancel();
    return super.close();
  }
}
