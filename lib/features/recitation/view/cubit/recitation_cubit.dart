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
      : super(RecitationState(reciter: _repo.reciter)) {
    _sub = _player.snapshots.listen(_onSnapshot);
  }

  final RecitationRepo _repo;
  final QuranRepo _quran;
  final AyahPlayer _player;
  late final StreamSubscription<PlayerSnapshot> _sub;

  /// Ayah of each queued track (null = basmala).
  List<AyahRef?> _queue = const [];

  /// Plays [surah] from [fromAyah] to its end. The basmala is recited first
  /// when starting at the top of a surah that has one.
  Future<void> playSurah(int surah, {int fromAyah = 1}) => _start(surah, fromAyah: fromAyah, single: false);

  /// Plays one ayah only.
  Future<void> playAyah(AyahRef ref) => _start(ref.surah, fromAyah: ref.ayah, single: true);

  Future<void> _start(int surah, {required int fromAyah, required bool single}) async {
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
    _queue = queue;
    emit(state.copyWith(
      surah: () => surah,
      surahName: info.nameAr,
      current: () => queue.first,
      buffering: true,
      error: false,
    ));
    try {
      await _player.setQueue(tracks);
      await _player.setRepeatOne(state.repeatOne);
      await _player.play();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(error: true, buffering: false, playing: false));
    }
  }

  void _onSnapshot(PlayerSnapshot s) {
    if (isClosed || !state.active) return;
    final i = s.index;
    final current = i != null && i < _queue.length ? _queue[i] : state.current;
    if (s.completed) {
      emit(state.copyWith(playing: false, buffering: false));
      return;
    }
    emit(state.copyWith(current: () => current, playing: s.playing, buffering: s.buffering));
  }

  Future<void> toggle() async {
    if (!state.active) return;
    state.playing ? await _player.pause() : await _player.play();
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

  Future<void> setReciter(Reciter reciter) async {
    if (reciter == state.reciter) return;
    await _repo.setReciter(reciter);
    final resume = state.active ? state.current : null;
    final surah = state.surah;
    emit(state.copyWith(reciter: reciter));
    if (surah != null) await playSurah(surah, fromAyah: resume?.ayah ?? 1);
  }

  Future<void> stop() async {
    await _player.stop();
    _queue = const [];
    emit(RecitationState(reciter: state.reciter, repeatOne: state.repeatOne));
  }

  @override
  Future<void> close() async {
    await _sub.cancel();
    await _player.dispose();
    return super.close();
  }
}
