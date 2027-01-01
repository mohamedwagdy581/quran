import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah_match.dart';
import '../../domain/models/surah.dart';
import '../../domain/repos/quran_repo.dart';

enum SearchBy { surah, juz }

/// The matches of one surah or juz.
typedef SearchGroup = ({int number, String label, int count});

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.surahs = const [],
    this.ayahs = const [],
    this.searching = false,
    this.by = SearchBy.surah,
    this.group,
  });

  final String query;
  final List<Surah> surahs;

  /// Every match in the Quran; the page shows [visible].
  final List<AyahMatch> ayahs;
  final bool searching;

  /// What [groups] and [group] count by.
  final SearchBy by;

  /// Number of the only surah or juz to show, or null for the whole Quran.
  final int? group;

  bool get tooShort => ArabicText.normalize(query).length < 2;

  int _groupOf(AyahMatch m) => by == SearchBy.surah ? m.ayah.surahNumber : m.ayah.juz;

  /// Surahs or juz with matches, in mushaf order.
  List<SearchGroup> get groups {
    final counts = <int, int>{};
    final labels = <int, String>{};
    for (final m in ayahs) {
      final n = _groupOf(m);
      counts[n] = (counts[n] ?? 0) + 1;
      labels[n] ??= by == SearchBy.surah ? m.surahName : 'الجزء ${ArabicText.digits(n)}';
    }
    return [for (final n in counts.keys) (number: n, label: labels[n]!, count: counts[n]!)];
  }

  List<AyahMatch> get visible => group == null ? ayahs : [for (final m in ayahs) if (_groupOf(m) == group) m];

  SearchState _with({SearchBy? by, required int? group}) => SearchState(
        query: query,
        surahs: surahs,
        ayahs: ayahs,
        searching: searching,
        by: by ?? this.by,
        group: group,
      );

  @override
  List<Object?> get props => [query, surahs, ayahs, searching, by, group];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._quran, {this.debounce = const Duration(milliseconds: 250)})
      : super(const SearchState());

  final QuranRepo _quran;
  final Duration debounce;
  Timer? _timer;

  void onQuery(String query) {
    _timer?.cancel();
    emit(SearchState(
      query: query,
      searching: true,
      surahs: state.surahs,
      ayahs: state.ayahs,
      by: state.by,
      group: state.group,
    ));
    _timer = Timer(debounce, () => _run(query));
  }

  Future<void> _run(String query) async {
    final q = ArabicText.normalize(query);
    if (q.length < 2) {
      if (!isClosed) emit(SearchState(query: query, by: state.by));
      return;
    }
    final all = await _quran.getSurahs();
    final surahs = all.where((s) => ArabicText.normalize(s.nameAr).contains(q)).toList();
    final ayahs = await _quran.search(query);
    if (isClosed || query != state.query) return;
    final next = SearchState(query: query, surahs: surahs, ayahs: ayahs, by: state.by, group: state.group);
    // A choice left from the last query must not hide every result of this one.
    emit(next.visible.isEmpty ? next._with(group: null) : next);
  }

  /// Shows only surah or juz [number]; the same one again shows all.
  void choose(int? number) => emit(state._with(group: number == state.group ? null : number));

  void groupBy(SearchBy by) {
    if (by != state.by) emit(state._with(by: by, group: null));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
