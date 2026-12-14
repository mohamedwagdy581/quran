import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../quran/domain/models/surah.dart';
import '../../../quran/domain/repos/quran_repo.dart';
import '../../domain/models/reciter.dart';
import '../../domain/repos/recitation_repo.dart';

class DownloadsState extends Equatable {
  const DownloadsState({
    required this.reciter,
    this.surahs = const [],
    this.downloaded = const {},
    this.progress = const {},
    this.failed = const {},
    this.bytes = 0,
  });

  final Reciter reciter;
  final List<Surah> surahs;
  final Set<int> downloaded;

  /// Surah → fraction done, for downloads in progress.
  final Map<int, double> progress;
  final Set<int> failed;
  final int bytes;

  DownloadsState copyWith({
    Reciter? reciter,
    List<Surah>? surahs,
    Set<int>? downloaded,
    Map<int, double>? progress,
    Set<int>? failed,
    int? bytes,
  }) {
    return DownloadsState(
      reciter: reciter ?? this.reciter,
      surahs: surahs ?? this.surahs,
      downloaded: downloaded ?? this.downloaded,
      progress: progress ?? this.progress,
      failed: failed ?? this.failed,
      bytes: bytes ?? this.bytes,
    );
  }

  @override
  List<Object?> get props => [reciter, surahs, downloaded, progress, failed, bytes];
}

class DownloadsCubit extends Cubit<DownloadsState> {
  DownloadsCubit(this._repo, this._quran, Reciter reciter) : super(DownloadsState(reciter: reciter));

  final RecitationRepo _repo;
  final QuranRepo _quran;
  final _cancelled = <int>{};

  Future<void> load() async {
    final surahs = await _quran.getSurahs();
    await _refresh(surahs: surahs);
  }

  Future<void> _refresh({List<Surah>? surahs}) async {
    final bytes = await _repo.usedBytes(state.reciter);
    if (isClosed) return;
    emit(state.copyWith(surahs: surahs, downloaded: _repo.downloadedSurahs(state.reciter), bytes: bytes));
  }

  Future<void> selectReciter(Reciter r) async {
    emit(DownloadsState(reciter: r, surahs: state.surahs));
    await _refresh();
  }

  Future<void> download(Surah s) async {
    if (state.progress.containsKey(s.number)) return;
    final reciter = state.reciter;
    _cancelled.remove(s.number);
    emit(state.copyWith(progress: {...state.progress, s.number: 0}, failed: {...state.failed}..remove(s.number)));
    var ok = true;
    try {
      await _repo.downloadSurah(
        reciter,
        s.number,
        s.ayahCount,
        isCancelled: () => isClosed || _cancelled.contains(s.number),
        onProgress: (p) {
          if (isClosed || reciter != state.reciter) return;
          emit(state.copyWith(progress: {...state.progress, s.number: p.done / p.total}));
        },
      );
    } catch (_) {
      ok = false;
    }
    if (isClosed || reciter != state.reciter) return;
    emit(state.copyWith(
      progress: {...state.progress}..remove(s.number),
      failed: ok || _cancelled.contains(s.number) ? null : {...state.failed, s.number},
    ));
    await _refresh();
  }

  void cancel(int surah) => _cancelled.add(surah);

  Future<void> delete(int surah) async {
    await _repo.deleteSurah(state.reciter, surah);
    await _refresh();
  }
}
