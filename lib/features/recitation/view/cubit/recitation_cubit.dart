import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../../quran/domain/models/ayah_ref.dart';
import '../../../quran/domain/repos/quran_repo.dart';
import '../../domain/models/reciter.dart';
import '../../domain/repos/ayah_player.dart';
import '../../domain/repos/recitation_repo.dart';
import 'recitation_state.dart';

/// App-wide recitation player. Lives in AppDI so playback keeps going while
/// the user moves between screens.
class RecitationCubit extends Cubit<RecitationState> {
  RecitationCubit(this._repo, this._quran, this._player)
      : super(RecitationState(
          reciter: _repo.reciter,
          surahRepeat: _repo.surahRepeat,
          autoNext: _repo.autoNext,
          repeatEach: _repo.repeatEach,
        )) {
    _sub = _player.snapshots.listen(_onSnapshot);
  }

  final RecitationRepo _repo;
  final QuranRepo _quran;
  final AyahPlayer _player;
  late final StreamSubscription<PlayerSnapshot> _sub;

  /// Ayah of each queued track (null = basmala).
  List<AyahRef?> _queue = const [];

  static const _surahCount = 114;

  /// The queue is one ayah only, so surah repeat and auto-next do not apply.
  bool _single = false;

  /// The end of the queue was handled; the engine reports it more than once.
  bool _ended = false;

  /// A queue is being loaded; snapshots still describe the old one.
  bool _loading = false;

  /// Bumped by every start and stop, so an outdated start gives up.
  int _run = 0;

  /// Plays [surah] from [fromAyah] to its end. The basmala is recited first
  /// when starting at the top of a surah that has one.
  Future<void> playSurah(int surah, {int fromAyah = 1}) => _start(surah, fromAyah: fromAyah);

  /// Plays one ayah only.
  Future<void> playAyah(AyahRef ref) => _start(ref.surah, fromAyah: ref.ayah, single: true);

  Future<void> _start(int surah, {int fromAyah = 1, bool single = false, int pass = 1, bool onward = false}) async {
    final run = ++_run;
    final info = await _quran.getSurah(surah);
    final r = state.reciter;
    final last = single ? fromAyah : info.ayahCount;
    final tracks = <AyahTrack>[];
    final queue = <AyahRef?>[];
    if (fromAyah == 1 && info.showsBasmala && !single) {
      tracks.add((uri: await _repo.ayahUri(r, 1, 1), surah: surah, ayah: null, title: 'البسملة', album: r.name));
      queue.add(null);
    }
    for (var a = fromAyah; a <= last; a++) {
      tracks.add((
        uri: await _repo.ayahUri(r, surah, a),
        surah: surah,
        ayah: a,
        title: 'سورة ${info.nameAr} · آية ${ArabicText.digits(a)}',
        album: r.name,
      ));
      queue.add(AyahRef(surah, a));
    }
    if (isClosed || run != _run) return;
    _queue = queue;
    _single = single;
    _ended = false;
    _loading = true;
    emit(state.copyWith(
      surah: () => surah,
      surahName: info.nameAr,
      current: () => queue.first,
      pass: pass,
      onward: onward,
      buffering: true,
      error: false,
    ));
    try {
      await _player.setQueue(tracks);
      if (run != _run) return;
      _loading = false;
      await _player.setRepeatOne(state.repeatOne);
      await _player.play();
    } catch (_) {
      if (isClosed || run != _run) return;
      _loading = false;
      emit(state.copyWith(error: true, buffering: false, playing: false));
    }
  }

  void _onSnapshot(PlayerSnapshot s) {
    if (isClosed || !state.active || _loading) return;
    if (s.completed) {
      if (_ended) return;
      _ended = true;
      unawaited(_onQueueEnd());
      return;
    }
    _ended = false;
    final i = s.index;
    final current = i != null && i < _queue.length ? _queue[i] : state.current;
    emit(state.copyWith(current: () => current, playing: s.playing, buffering: s.buffering));
  }

  /// Repeats the surah, moves to the next one, or stops.
  Future<void> _onQueueEnd() async {
    final surah = state.surah!;
    if (!_single) {
      if (state.repeats == RecitationState.endless || state.pass < state.repeats) {
        return _restart(pass: state.pass + 1);
      }
      if (state.autoNext && surah < _surahCount) return _start(surah + 1, onward: true);
    }
    emit(state.copyWith(playing: false, buffering: false));
  }

  /// Plays the surah again from its top, reusing the queue when it is whole.
  Future<void> _restart({required int pass}) async {
    final first = _queue.first;
    if (first != null && first.ayah != 1) return _start(state.surah!, pass: pass, onward: state.onward);
    final run = _run;
    emit(state.copyWith(pass: pass, current: () => first));
    await _player.seekToIndex(0);
    if (run == _run) await _player.play();
  }

  Future<void> toggle() async {
    if (!state.active) return;
    if (state.playing) return _player.pause();
    if (_ended) {
      if (!_single) return _restart(pass: 1);
      await _player.seekToIndex(0);
    }
    await _player.play();
  }

  Future<void> next() => _step(1);
  Future<void> previous() => _step(-1);

  Future<void> _step(int delta) async {
    final i = _queue.indexOf(state.current) + delta;
    if (i >= 0 && i < _queue.length) await _player.seekToIndex(i);
  }

  Future<void> toggleRepeat() async {
    final on = !state.repeatOne;
    emit(state.copyWith(repeatOne: on));
    await _player.setRepeatOne(on);
  }

  /// Plays the current or next chosen surah [times] times
  /// ([RecitationState.endless] = no limit).
  Future<void> setSurahRepeat(int times) async {
    final n = times.clamp(RecitationState.endless, RecitationState.maxSurahRepeat);
    if (state.repeatOne && n != 1) await toggleRepeat(); // a looping ayah never ends the surah
    emit(state.copyWith(surahRepeat: n, onward: false));
    await _repo.setSurahRepeat(n);
  }

  Future<void> setAutoNext(bool on) async {
    emit(state.copyWith(autoNext: on));
    await _repo.setAutoNext(on);
  }

  Future<void> setRepeatEach(bool on) async {
    emit(state.copyWith(repeatEach: on));
    await _repo.setRepeatEach(on);
  }

  Future<void> setReciter(Reciter reciter) async {
    if (reciter == state.reciter) return;
    await _repo.setReciter(reciter);
    final resume = state.active ? state.current : null;
    final surah = state.surah;
    emit(state.copyWith(reciter: reciter));
    if (surah != null) await _start(surah, fromAyah: resume?.ayah ?? 1, pass: state.pass, onward: state.onward);
  }

  Future<void> stop() async {
    _run++;
    _loading = false;
    _queue = const [];
    emit(RecitationState(
      reciter: state.reciter,
      repeatOne: state.repeatOne,
      surahRepeat: state.surahRepeat,
      autoNext: state.autoNext,
      repeatEach: state.repeatEach,
    ));
    await _player.stop();
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    await _player.dispose();
    return super.close();
  }
}
