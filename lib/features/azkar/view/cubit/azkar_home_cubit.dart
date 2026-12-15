import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_error.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/models/azkar_category.dart';
import '../../domain/models/azkar_collection.dart';
import '../../domain/repos/azkar_repo.dart';
import 'azkar_home_state.dart';

class AzkarHomeCubit extends Cubit<AzkarHomeState> {
  AzkarHomeCubit(this._repo) : super(const AzkarHomeState());

  final AzkarRepo _repo;

  static const todayIds = ['morning', 'evening'];

  /// Also called when coming back from a reader, to refresh today's progress.
  Future<void> load() async {
    if (state.status != LoadStatus.success) {
      emit(state.copyWith(status: LoadStatus.loading));
    }
    try {
      final categories = await _repo.getCollection(AzkarCollection.muslim);
      final today = [
        for (final c in categories)
          if (todayIds.contains(c.id)) _todayOf(c),
      ];
      emit(
        state.copyWith(
          status: LoadStatus.success,
          today: today,
          zikrOfDay: await _repo.zikrOfTheDay(),
          categoriesCount: categories.length,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: AppError.message(e)),
      );
    }
  }

  TodayProgress _todayOf(AzkarCategory c) {
    final p = _repo.progressOf(c);
    return TodayProgress(
      id: c.id,
      title: c.title,
      done: p.done,
      total: p.total,
      doneToday: p.doneToday,
    );
  }
}
