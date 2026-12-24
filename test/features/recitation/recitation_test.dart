import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/domain/models/ayah_ref.dart';
import 'package:quran/features/recitation/data/repos/recitation_repo_impl.dart';
import 'package:quran/features/recitation/domain/models/reciter.dart';
import 'package:quran/features/recitation/domain/repos/ayah_player.dart';
import 'package:quran/features/recitation/view/cubit/recitation_cubit.dart';
import 'package:quran/features/recitation/view/cubit/recitation_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakePlayer implements AyahPlayer {
  final ctrl = StreamController<PlayerSnapshot>.broadcast();
  List<AyahTrack> queue = [];
  bool loopOne = false;
  int? index;
  bool playing = false;

  void emitIndex(int i) {
    index = i;
    ctrl.add((index: i, playing: true, buffering: false, completed: false));
  }

  /// The engine reports the end more than once (state and index streams).
  void finish() {
    for (var i = 0; i < 2; i++) {
      ctrl.add((index: index, playing: true, buffering: false, completed: true));
    }
  }

  @override
  Stream<PlayerSnapshot> get snapshots => ctrl.stream;
  @override
  Future<void> setQueue(List<AyahTrack> tracks, {int startIndex = 0}) async {
    queue = tracks;
    index = startIndex;
  }

  @override
  Future<void> play() async => playing = true;
  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> seekToIndex(int i) async => emitIndex(i);
  @override
  Future<void> setRepeatOne(bool on) async => loopOne = on;
  @override
  Future<void> stop() async => playing = false;
  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());
  late Directory tmp;
  late PrefsStorage storage;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    tmp = await Directory.systemTemp.createTemp('recitation_test');
  });
  tearDown(() => tmp.delete(recursive: true));

  RecitationRepoImpl repo({http.Client? client}) =>
      RecitationRepoImpl(storage, rootDir: () async => tmp, client: client ?? MockClient((_) async => http.Response('', 404)));

  test('everyayah file naming and urls', () {
    expect(Reciter.fileName(2, 255), '002255.mp3');
    expect(Reciter.all.first.remoteUri(1, 1).toString(), 'https://everyayah.com/data/Alafasy_128kbps/001001.mp3');
    expect(Reciter.all.map((r) => r.id).toSet(), hasLength(Reciter.all.length));
  });

  test('reciter choice is remembered', () async {
    final r = repo();
    expect(r.reciter, Reciter.all.first);
    await r.setReciter(Reciter.byId('husary'));
    expect(repo().reciter.id, 'husary');
  });

  test('download stores every ayah, then plays from disk; delete removes it', () async {
    var calls = 0;
    final r = repo(client: MockClient((req) async {
      calls++;
      return http.Response.bytes([1, 2, 3], 200);
    }));
    final reciter = Reciter.all.first;
    final seen = <int>[];
    await r.downloadSurah(reciter, 1, 7, onProgress: (p) => seen.add(p.done));
    expect(calls, 7);
    expect(seen.last, 7);
    expect(r.downloadedSurahs(reciter), {1});
    expect((await r.ayahUri(reciter, 1, 3)).scheme, 'file');
    expect(await r.usedBytes(reciter), 21);

    await r.downloadSurah(reciter, 1, 7); // already there: no new requests
    expect(calls, 7);

    await r.deleteSurah(reciter, 1);
    expect(r.downloadedSurahs(reciter), isEmpty);
    expect((await r.ayahUri(reciter, 1, 3)).scheme, 'https');
    expect(await r.usedBytes(reciter), 0);
  });

  test('a failed file fails the download and the surah is not marked', () async {
    final r = repo(client: MockClient((req) async =>
        req.url.path.endsWith('001004.mp3') ? http.Response('', 500) : http.Response.bytes([1], 200)));
    await expectLater(r.downloadSurah(Reciter.all.first, 1, 7), throwsA(isA<HttpException>()));
    expect(r.downloadedSurahs(Reciter.all.first), isEmpty);
  });

  test('playing a surah queues basmala then every ayah, and follows the player', () async {
    final player = FakePlayer();
    final cubit = RecitationCubit(repo(), quran, player);
    await cubit.playSurah(112);
    expect(player.queue, hasLength(5)); // basmala + 4
    expect(player.queue.first.ayah, isNull);
    expect(player.playing, isTrue);
    expect(cubit.state.surahName, isNotEmpty);

    player.emitIndex(3);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.current, const AyahRef(112, 3));

    await cubit.next();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.current, const AyahRef(112, 4));
    await cubit.close();
  });

  test('no basmala for At-Tawbah or when starting mid-surah; single ayah', () async {
    final player = FakePlayer();
    final cubit = RecitationCubit(repo(), quran, player);
    await cubit.playSurah(9);
    expect(player.queue.first.ayah, 1);
    await cubit.playSurah(2, fromAyah: 284);
    expect(player.queue.map((t) => t.ayah), [284, 285, 286]);
    await cubit.playAyah(const AyahRef(2, 255));
    expect(player.queue.single.ayah, 255);
    await cubit.toggleRepeat();
    expect(player.loopOne, isTrue);
    await cubit.stop();
    expect(cubit.state.active, isFalse);
    expect(cubit.state.repeatOne, isTrue);
    await cubit.close();
  });

  test('changing reciter mid-surah resumes at the same ayah', () async {
    final player = FakePlayer();
    final cubit = RecitationCubit(repo(), quran, player);
    await cubit.playSurah(1);
    player.emitIndex(4); // Fatiha has no separate basmala → ayah 5
    await Future<void>.delayed(Duration.zero);
    await cubit.setReciter(Reciter.byId('minshawy'));
    expect(player.queue.first.ayah, 5);
    expect(player.queue.first.uri.toString(), contains('Minshawy'));
    await cubit.close();
  });

  group('surah repeat and auto-next', () {
    late FakePlayer player;
    late RecitationCubit cubit;
    setUp(() {
      player = FakePlayer();
      cubit = RecitationCubit(repo(), quran, player);
    });
    tearDown(() => cubit.close());

    Future<void> finish() async {
      player.finish();
      await pumpEventQueue();
    }

    test('stops at the end by default, and play starts it over', () async {
      await cubit.playSurah(112);
      player.emitIndex(4);
      await finish();
      expect(cubit.state.surah, 112);
      expect(cubit.state.playing, isFalse);

      await cubit.toggle();
      await pumpEventQueue();
      expect(player.index, 0);
      expect(cubit.state.playing, isTrue);
    });

    test('repeats the surah the chosen number of times, then stops', () async {
      await cubit.setSurahRepeat(3);
      await cubit.playSurah(112);
      expect(cubit.state.pass, 1);
      for (final pass in [2, 3]) {
        player.emitIndex(4);
        await finish();
        expect(cubit.state.pass, pass);
        expect(player.index, 0);
        expect(cubit.state.playing, isTrue);
      }
      await finish();
      expect(cubit.state.pass, 3);
      expect(cubit.state.playing, isFalse);
    });

    test('endless repeat never moves on', () async {
      await cubit.setSurahRepeat(RecitationState.endless);
      await cubit.setAutoNext(true);
      await cubit.playSurah(112);
      for (var i = 0; i < 5; i++) {
        await finish();
      }
      expect(cubit.state.surah, 112);
      expect(cubit.state.pass, 6);
      expect(cubit.state.playing, isTrue);
    });

    test('repeats start from the top even when playback began mid-surah', () async {
      await cubit.setSurahRepeat(2);
      await cubit.playSurah(112, fromAyah: 3);
      expect(player.queue, hasLength(2));
      await finish();
      expect(player.queue, hasLength(5)); // basmala + 4
      expect(cubit.state.pass, 2);
    });

    test('repeats only the chosen surah; the ones after it play once', () async {
      await cubit.setSurahRepeat(2);
      await cubit.setAutoNext(true);
      await cubit.playSurah(1);
      await finish();
      expect((cubit.state.surah, cubit.state.pass, cubit.state.repeats), (1, 2, 2));
      await finish();
      expect((cubit.state.surah, cubit.state.pass, cubit.state.repeats), (2, 1, 1));
      await cubit.setReciter(Reciter.byId('minshawy'));
      expect(cubit.state.repeats, 1);
      await finish();
      expect((cubit.state.surah, cubit.state.pass, cubit.state.repeats), (3, 1, 1));

      // A surah the user picks, or a count set while listening, repeats again.
      await cubit.setSurahRepeat(3);
      expect(cubit.state.repeats, 3);
      await finish();
      expect((cubit.state.surah, cubit.state.pass), (3, 2));
      await cubit.playSurah(112);
      expect(cubit.state.repeats, 3);
    });

    test('repeat-each plays the surah twice, then the next one twice', () async {
      await cubit.setSurahRepeat(2);
      await cubit.setRepeatEach(true);
      await cubit.setAutoNext(true);
      await cubit.playSurah(112);
      await finish();
      expect((cubit.state.surah, cubit.state.pass), (112, 2));
      await finish();
      expect((cubit.state.surah, cubit.state.pass), (113, 1));
      expect(player.queue.last.surah, 113);
      await finish();
      expect((cubit.state.surah, cubit.state.pass), (113, 2));
    });

    test('auto-next stops after An-Nas and ignores single ayahs', () async {
      await cubit.setAutoNext(true);
      await cubit.playSurah(114);
      await finish();
      expect(cubit.state.surah, 114);
      expect(cubit.state.playing, isFalse);

      await cubit.playAyah(const AyahRef(2, 255));
      await finish();
      expect(cubit.state.surah, 2);
      expect(cubit.state.playing, isFalse);
    });

    test('changing reciter keeps the current pass', () async {
      await cubit.setSurahRepeat(3);
      await cubit.playSurah(112);
      await finish();
      await cubit.setReciter(Reciter.byId('minshawy'));
      expect(cubit.state.pass, 2);
    });

    test('surah repeat turns ayah repeat off', () async {
      await cubit.toggleRepeat();
      await cubit.setSurahRepeat(2);
      expect(cubit.state.repeatOne, isFalse);
      expect(player.loopOne, isFalse);
    });

    test('stopping while a surah is being queued keeps the player off', () async {
      final starting = cubit.playSurah(2);
      await cubit.stop();
      await starting;
      expect(cubit.state.active, isFalse);
      expect(player.playing, isFalse);
    });

    test('options are remembered', () async {
      await cubit.setSurahRepeat(4);
      await cubit.setAutoNext(true);
      await cubit.setRepeatEach(true);
      final again = RecitationCubit(repo(), quran, FakePlayer());
      expect(again.state.surahRepeat, 4);
      expect(again.state.autoNext, isTrue);
      expect(again.state.repeatEach, isTrue);
      await again.close();
    });
  });
}
