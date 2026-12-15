import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_error.dart';
import '../../../../core/utils/load_status.dart';
import 'azkar_content_state.dart';

/// Loads read-only content (names, mobasharon, Quran duas, ruqyah).
///
/// Each page provides it with its own type, e.g.
/// `AzkarContentCubit<Ruqyah>(repo.getRuqyah)`.
class AzkarContentCubit<T> extends Cubit<AzkarContentState<T>> {
  AzkarContentCubit(this._loader) : super(AzkarContentState<T>());

  final Future<T> Function() _loader;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      emit(state.copyWith(status: LoadStatus.success, data: await _loader()));
    } catch (e) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: AppError.message(e)),
      );
    }
  }
}
