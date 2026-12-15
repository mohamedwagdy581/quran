import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_error.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/repos/azkar_repo.dart';
import 'zikr_reader_state.dart';

/// Counter reader of one category; progress is saved for the current day.
class ZikrReaderCubit extends Cubit<ZikrReaderState> {
  ZikrReaderCubit(this._repo, this.categoryId) : super(const ZikrReaderState());

  final AzkarRepo _repo;
  final String categoryId;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final category = await _repo.getCategory(categoryId);
      final progress = _repo.progressOf(category);
      emit(
        state.copyWith(
          status: LoadStatus.success,
          category: category,
          left: progress.left,
          doneToday: progress.doneToday,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: AppError.message(e)),
      );
    }
  }

  /// Counts one repetition of the zikr at [index]; ignored once it is done.
  Future<void> tap(int index) async {
    if (index < 0 || index >= state.total || state.left[index] == 0) return;
    final left = [...state.left]..[index] -= 1;
    final completesNow = left.every((n) => n == 0);
    emit(
      state.copyWith(left: left, doneToday: state.doneToday || completesNow),
    );
    await _repo.saveProgress(categoryId, left);
    if (completesNow) await _repo.markDoneToday(categoryId);
  }

  /// Starts the counters again; a category finished today stays "done".
  Future<void> reset() async {
    final category = state.category;
    if (category == null) return;
    final left = [for (final z in category.items) z.count];
    emit(state.copyWith(left: left));
    await _repo.saveProgress(categoryId, left);
  }
}
