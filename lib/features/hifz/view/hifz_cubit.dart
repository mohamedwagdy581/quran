import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../quran/domain/models/ayah.dart';
import '../../quran/domain/models/ayah_ref.dart';
import '../../quran/domain/repos/quran_repo.dart';
import '../data/hifz_repo.dart';

/// Reciting [ayahs] from memory: what comes after the position is hidden.
class HifzState extends Equatable {
  const HifzState({this.ayahs = const [], this.at = 0, this.words = 0, this.mistakes = const {}});

  /// Ayahs being recited, of one surah; empty when the mode is off.
  final List<Ayah> ayahs;

  /// Index in [ayahs] of the one being recited, and how many of its words show.
  final int at, words;

  /// Ayahs marked to review, in mushaf order.
  final Set<AyahRef> mistakes;

  bool get active => ayahs.isNotEmpty;
  AyahRef? get current => active ? ayahs[at].ref : null;
  bool get done => active && at == ayahs.length - 1 && words == wordsIn(ayahs[at]);

  /// Words of [a]; its number, always the last one of the text, is not one.
  static int wordsIn(Ayah a) => ' '.allMatches(a.text).length;

  /// Part of `a.text` to hide, or null. Never holds the ayah's number.
  ({int start, int end})? hiddenIn(Ayah a) {
    final i = active && a.surahNumber == ayahs.first.surahNumber ? a.number - ayahs.first.number : -1;
    if (i < at || i >= ayahs.length) return null;
    final shown = i == at ? words : 0;
    if (shown >= wordsIn(a)) return null;
    var start = 0;
    for (var w = 0; w < shown; w++) {
      start = a.text.indexOf(' ', start) + 1;
    }
    return (start: start, end: a.text.lastIndexOf(' '));
  }

  HifzState copyWith({int? at, int? words, Set<AyahRef>? mistakes}) => HifzState(
        ayahs: ayahs,
        at: at ?? this.at,
        words: words ?? this.words,
        mistakes: mistakes ?? this.mistakes,
      );

  @override
  List<Object?> get props => [ayahs, at, words, mistakes];
}

class HifzCubit extends Cubit<HifzState> {
  HifzCubit(this._quran, this._repo) : super(HifzState(mistakes: _repo.mistakes()));

  final QuranRepo _quran;
  final HifzRepo _repo;

  /// Hides ayahs [from] to [to] of [surah].
  Future<void> start(int surah, {required int from, required int to}) async {
    final all = await _quran.getSurahAyahs(surah);
    final (a, b) = (from.clamp(1, all.length), to.clamp(1, all.length));
    final ayahs = all.sublist((a < b ? a : b) - 1, a < b ? b : a);
    if (!isClosed) emit(HifzState(ayahs: ayahs, mistakes: state.mistakes));
  }

  void nextWord() {
    final s = state;
    if (!s.active || s.done) return;
    emit(s.words < HifzState.wordsIn(s.ayahs[s.at])
        ? s.copyWith(words: s.words + 1)
        : s.copyWith(at: s.at + 1, words: 1));
  }

  /// Shows the rest of the ayah begun, or the whole of the next one.
  void nextAyah() {
    final s = state;
    if (!s.active || s.done) return;
    final at = s.words < HifzState.wordsIn(s.ayahs[s.at]) ? s.at : s.at + 1;
    emit(s.copyWith(at: at, words: HifzState.wordsIn(s.ayahs[at])));
  }

  /// Hides the whole range again.
  void restart() => emit(state.copyWith(at: 0, words: 0));

  void stop() => emit(HifzState(mistakes: state.mistakes));

  /// Marks the ayah being recited for review, or takes its mark away.
  Future<void> toggleMistake() async {
    final ref = state.current;
    if (ref == null) return;
    state.mistakes.contains(ref) ? await removeMistake(ref) : await _save({...state.mistakes, ref});
  }

  Future<void> removeMistake(AyahRef ref) => _save({...state.mistakes}..remove(ref));

  Future<void> _save(Set<AyahRef> refs) async {
    final sorted = (refs.toList()..sort((a, b) => a.surah != b.surah ? a.surah - b.surah : a.ayah - b.ayah)).toSet();
    emit(state.copyWith(mistakes: sorted));
    await _repo.saveMistakes(sorted);
  }
}
