import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_ref.dart';
import '../../domain/models/last_read.dart';
import '../../domain/repos/quran_repo.dart';
import '../../domain/repos/reading_progress_repo.dart';

/// A bookmark with what the list needs to show it.
typedef BookmarkItem = ({Ayah ayah, String surahName});

class BookmarksState extends Equatable {
  const BookmarksState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.lastRead,
    this.lastReadSurah = '',
  });

  final LoadStatus status;
  final List<BookmarkItem> items;
  final LastRead? lastRead;
  final String lastReadSurah;

  @override
  List<Object?> get props => [status, items, lastRead, lastReadSurah];
}

class BookmarksCubit extends Cubit<BookmarksState> {
  BookmarksCubit(this._quran, this._progress) : super(const BookmarksState());

  final QuranRepo _quran;
  final ReadingProgressRepo _progress;

  Future<void> load() async {
    final surahs = await _quran.getSurahs();
    final items = <BookmarkItem>[];
    for (final b in _progress.getBookmarks()) {
      final ayah = await _quran.getAyah(b.ref.surah, b.ref.ayah);
      if (ayah != null) items.add((ayah: ayah, surahName: surahs[ayah.surahNumber - 1].nameAr));
    }
    final last = _progress.getLastRead();
    if (isClosed) return;
    emit(BookmarksState(
      status: LoadStatus.success,
      items: items,
      lastRead: last,
      lastReadSurah: last == null ? '' : surahs[last.ref.surah - 1].nameAr,
    ));
  }

  Future<void> remove(AyahRef ref) async {
    await _progress.removeBookmark(ref);
    await load();
  }
}
