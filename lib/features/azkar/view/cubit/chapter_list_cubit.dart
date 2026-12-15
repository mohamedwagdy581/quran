import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/app_error.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/load_status.dart';
import '../../domain/models/azkar_category.dart';
import '../../domain/models/azkar_collection.dart';
import '../../domain/repos/azkar_repo.dart';
import 'chapter_list_state.dart';

class ChapterListCubit extends Cubit<ChapterListState> {
  ChapterListCubit(this._repo, this.collection)
    : super(const ChapterListState());

  final AzkarRepo _repo;
  final AzkarCollection collection;

  /// Normalised title and text of each chapter, built once for search.
  List<(String, String)> _index = const [];

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final chapters = await _repo.getCollection(collection);
      _index = [
        for (final c in chapters)
          (
            ArabicText.normalize(c.title),
            ArabicText.normalize(c.items.map((z) => z.text).join(' ')),
          ),
      ];
      emit(
        state.copyWith(
          status: LoadStatus.success,
          chapters: chapters,
          visible: _filter(chapters, state.query),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: LoadStatus.failure, error: AppError.message(e)),
      );
    }
  }

  void search(String query) {
    emit(state.copyWith(query: query, visible: _filter(state.chapters, query)));
  }

  /// Title matches first, then chapters whose text contains the query.
  List<AzkarCategory> _filter(List<AzkarCategory> chapters, String query) {
    final q = ArabicText.normalize(query);
    if (q.isEmpty) return chapters;
    final byTitle = <AzkarCategory>[];
    final byText = <AzkarCategory>[];
    for (var i = 0; i < chapters.length; i++) {
      if (_index[i].$1.contains(q)) {
        byTitle.add(chapters[i]);
      } else if (_index[i].$2.contains(q)) {
        byText.add(chapters[i]);
      }
    }
    return [...byTitle, ...byText];
  }
}
