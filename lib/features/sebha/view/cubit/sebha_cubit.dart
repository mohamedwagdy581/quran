import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/load_status.dart';
import '../../domain/models/sebha_phrase.dart';
import '../../domain/models/sebha_stats.dart';
import '../../domain/repos/sebha_repo.dart';
import 'sebha_state.dart';

class SebhaCubit extends Cubit<SebhaState> {
  SebhaCubit(
    this._repo, {
    DateTime Function()? now,
    this.saveDelay = const Duration(milliseconds: 400),
  })  : _now = now ?? DateTime.now,
        super(SebhaState.initial);

  final SebhaRepo _repo;
  final DateTime Function() _now;

  /// Taps are written to storage once the user pauses for this long, so a
  /// fast tapping streak costs one write instead of one per tap.
  final Duration saveDelay;

  static const maxPhraseLength = 60;

  Timer? _saveTimer;
  bool _dirty = false;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final data = _repo.load();
      emit(SebhaState(
        status: LoadStatus.success,
        phrases: [...SebhaPhrase.builtIns, ...data.customPhrases],
        selectedId: data.selectedId,
        target: data.target,
        count: data.count,
        stats: data.stats,
      ));
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  /// One tasbeeh. Returns true when this tap completed a round of the target
  /// (the page uses it for the strong haptic and the SnackBar).
  bool increment() {
    final count = state.count + 1;
    final done = state.hasTarget && count % state.target == 0;
    final stats = state.stats
        .forDay(SebhaStats.dayKey(_now()))
        .add(state.selectedId, completedRound: done);
    emit(state.copyWith(count: count, stats: stats));
    _scheduleSave();
    return done;
  }

  Future<void> resetCount() async {
    await flush();
    if (isClosed) return;
    emit(state.copyWith(count: 0));
    await _saveSelection();
  }

  /// Selecting a phrase starts a new counter.
  Future<void> selectPhrase(String id) async {
    if (state.phrases.every((p) => p.id != id)) return;
    await flush();
    if (isClosed) return;
    emit(state.copyWith(selectedId: id, count: 0));
    await _saveSelection();
  }

  /// Changing the target starts a new counter.
  Future<void> setTarget(int target) async {
    if (!SebhaRepo.targets.contains(target)) return;
    await flush();
    if (isClosed) return;
    emit(state.copyWith(target: target, count: 0));
    await _saveSelection();
  }

  /// Null if [text] can be added, else an Arabic error message.
  String? validatePhrase(String text) {
    final t = text.trim();
    if (t.isEmpty) return 'اكتب الذكر';
    if (t.length > maxPhraseLength) return 'الذكر طويل جدًا';
    if (state.phrases.any((p) => p.text == t)) return 'هذا الذكر موجود بالفعل';
    return null;
  }

  /// Adds a custom phrase and selects it. Returns false if [text] is invalid.
  Future<bool> addCustomPhrase(String text) async {
    if (validatePhrase(text) != null) return false;
    await flush();
    if (isClosed) return false;
    final phrase = SebhaPhrase.custom(_newId(), text.trim());
    final phrases = [...state.phrases, phrase];
    emit(state.copyWith(phrases: phrases, selectedId: phrase.id, count: 0));
    await _repo.saveCustomPhrases(_custom(phrases));
    await _saveSelection();
    return true;
  }

  /// Removes a custom phrase (built-ins can't be deleted). If it was selected,
  /// the first built-in becomes selected with a new counter.
  Future<void> deleteCustomPhrase(String id) async {
    final phrase = state.phrases.where((p) => p.id == id).firstOrNull;
    if (phrase == null || !phrase.isCustom) return;
    await flush();
    if (isClosed) return;
    final phrases = state.phrases.where((p) => p.id != id).toList();
    final wasSelected = state.selectedId == id;
    emit(state.copyWith(
      phrases: phrases,
      selectedId: wasSelected ? SebhaPhrase.builtIns.first.id : null,
      count: wasSelected ? 0 : null,
      stats: state.stats.withoutPhrase(id),
    ));
    await _repo.saveCustomPhrases(_custom(phrases));
    await _repo.saveProgress(count: state.count, stats: state.stats);
    await _saveSelection();
  }

  /// Writes any pending taps now.
  Future<void> flush() async {
    _saveTimer?.cancel();
    _saveTimer = null;
    if (!_dirty) return;
    _dirty = false;
    await _repo.saveProgress(count: state.count, stats: state.stats);
  }

  @override
  Future<void> close() async {
    await flush();
    return super.close();
  }

  void _scheduleSave() {
    _dirty = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(saveDelay, flush);
  }

  Future<void> _saveSelection() => _repo.saveSelection(
        phraseId: state.selectedId,
        target: state.target,
        count: state.count,
      );

  String _newId() {
    final base = 'c${_now().microsecondsSinceEpoch}';
    var id = base;
    for (var i = 1; state.phrases.any((p) => p.id == id); i++) {
      id = '${base}_$i';
    }
    return id;
  }

  static List<SebhaPhrase> _custom(List<SebhaPhrase> all) =>
      all.where((p) => p.isCustom).toList();
}
