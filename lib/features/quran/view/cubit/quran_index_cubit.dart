import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/repos/quran_repo.dart';
import '../../domain/repos/reading_progress_repo.dart';
import 'quran_index_state.dart';

class QuranIndexCubit extends Cubit<QuranIndexState> {
  QuranIndexCubit(this._quran, this._progress) : super(const QuranIndexState());

  final QuranRepo _quran;
  final ReadingProgressRepo _progress;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final surahs = await _quran.getSurahs();
      final juz = await _quran.getJuzList();
      if (isClosed) return;
      emit(state.copyWith(
        status: LoadStatus.success,
        surahs: surahs,
        juz: juz,
        lastRead: _progress.getLastRead(),
      ));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  /// Called when the user comes back from the reader.
  void refreshLastRead() => emit(state.copyWith(lastRead: _progress.getLastRead()));

  void selectTab(IndexTab tab) => emit(state.copyWith(tab: tab));
}
