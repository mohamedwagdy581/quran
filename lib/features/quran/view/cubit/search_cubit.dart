import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah_match.dart';
import '../../domain/models/surah.dart';
import '../../domain/repos/quran_repo.dart';

class SearchState extends Equatable {
  const SearchState({this.query = '', this.surahs = const [], this.ayahs = const [], this.searching = false});

  final String query;
  final List<Surah> surahs;
  final List<AyahMatch> ayahs;
  final bool searching;

  bool get tooShort => ArabicText.normalize(query).length < 2;

  @override
  List<Object?> get props => [query, surahs, ayahs, searching];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit(this._quran, {this.debounce = const Duration(milliseconds: 250)})
      : super(const SearchState());

  final QuranRepo _quran;
  final Duration debounce;
  Timer? _timer;

  void onQuery(String query) {
    _timer?.cancel();
    emit(SearchState(query: query, searching: true, surahs: state.surahs, ayahs: state.ayahs));
    _timer = Timer(debounce, () => _run(query));
  }

  Future<void> _run(String query) async {
    final q = ArabicText.normalize(query);
    if (q.length < 2) {
      if (!isClosed) emit(SearchState(query: query));
      return;
    }
    final all = await _quran.getSurahs();
    final surahs = all.where((s) => ArabicText.normalize(s.nameAr).contains(q)).toList();
    final ayahs = await _quran.search(query);
    if (isClosed || query != state.query) return;
    emit(SearchState(query: query, surahs: surahs, ayahs: ayahs));
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
