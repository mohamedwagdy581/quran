import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/translation.dart';
import '../domain/translation_repo.dart';

class TranslationState extends Equatable {
  const TranslationState({
    this.translation,
    this.surah,
    this.ayahs = const {},
    this.loading = false,
    this.failed = false,
  });

  /// Null while translations are off.
  final Translation? translation;
  final int? surah;

  /// Translations of [surah], keyed by ayah number. Empty until loaded.
  final Map<int, AyahTranslation> ayahs;
  final bool loading;
  final bool failed;

  @override
  List<Object?> get props => [translation, surah, ayahs, loading, failed];
}

/// Translation of the surah open in verses mode.
class TranslationCubit extends Cubit<TranslationState> {
  TranslationCubit(this._repo) : super(const TranslationState());

  final TranslationRepo _repo;

  /// Goes up with every request, so an answer that comes late is ignored.
  int _request = 0;

  Future<void> load(Translation? translation, int surah) async {
    if (translation == state.translation && surah == state.surah) return;
    await _load(translation, surah);
  }

  Future<void> retry() async {
    final surah = state.surah;
    if (state.failed && surah != null) await _load(state.translation, surah);
  }

  Future<void> _load(Translation? translation, int surah) async {
    final request = ++_request;
    emit(TranslationState(translation: translation, surah: surah, loading: translation != null));
    if (translation == null) return;
    TranslationState next;
    try {
      next = TranslationState(translation: translation, surah: surah, ayahs: await _repo.surah(translation, surah));
    } catch (_) {
      next = TranslationState(translation: translation, surah: surah, failed: true);
    }
    if (!isClosed && request == _request) emit(next);
  }
}
