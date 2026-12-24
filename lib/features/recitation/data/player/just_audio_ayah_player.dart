import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../domain/repos/ayah_player.dart';

/// [AyahPlayer] on just_audio, with lock-screen controls from
/// just_audio_background. The engine is created on first use.
class JustAudioAyahPlayer implements AyahPlayer {
  AudioPlayer? _player;
  final _out = StreamController<PlayerSnapshot>.broadcast();
  StreamSubscription<void>? _sub;

  AudioPlayer get _p {
    final existing = _player;
    if (existing != null) return existing;
    final p = AudioPlayer();
    _sub = Rx.combine(p).listen(_out.add);
    return _player = p;
  }

  @override
  Stream<PlayerSnapshot> get snapshots => _out.stream;

  @override
  Future<void> setQueue(List<AyahTrack> tracks, {int startIndex = 0}) async {
    await _p.setAudioSources(
      [
        for (final t in tracks)
          AudioSource.uri(
            t.uri,
            tag: MediaItem(id: '${t.surah}:${t.ayah ?? 0}:${t.uri}', title: t.title, album: t.album),
          ),
      ],
      initialIndex: startIndex,
    );
  }

  @override
  Future<void> play() async => unawaited(_p.play());

  @override
  Future<void> pause() => _p.pause();

  @override
  Future<void> seekToIndex(int index) async {
    // On iOS, jumping to another track after the end while still "playing"
    // leaves the engine reporting `completed` for good, so the next end is
    // never seen. Pausing around the jump resets it.
    final resume = _p.playing && _p.processingState == ProcessingState.completed;
    if (resume) await _p.pause();
    await _p.seek(Duration.zero, index: index);
    if (resume) await play();
  }

  @override
  Future<void> setRepeatOne(bool on) => _p.setLoopMode(on ? LoopMode.one : LoopMode.off);

  @override
  Future<void> stop() async => _player?.stop();

  @override
  Future<void> dispose() async {
    await _sub?.cancel();
    await _player?.dispose();
    await _out.close();
  }
}

/// Merges the player's index and state streams into snapshots.
abstract final class Rx {
  static Stream<PlayerSnapshot> combine(AudioPlayer p) {
    late StreamController<PlayerSnapshot> c;
    final subs = <StreamSubscription<void>>[];
    void emit() {
      final s = p.playerState;
      c.add((
        index: p.currentIndex,
        playing: s.playing,
        buffering: s.processingState == ProcessingState.loading || s.processingState == ProcessingState.buffering,
        completed: s.processingState == ProcessingState.completed,
      ));
    }

    c = StreamController<PlayerSnapshot>(
      onListen: () {
        subs
          ..add(p.playerStateStream.listen((_) => emit()))
          ..add(p.currentIndexStream.listen((_) => emit()));
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return c.stream;
  }
}
