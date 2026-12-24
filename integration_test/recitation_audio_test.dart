import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/features/recitation/view/cubit/recitation_state.dart';

/// Plays real audio (needs the internet):
/// `flutter test integration_test/recitation_audio_test.dart -d <device>`.
/// `flutter test` uninstalls the app afterwards, so on a phone in use run it
/// with `flutter run --profile -t` instead.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await JustAudioBackground.init(androidNotificationChannelId: 'test.audio', androidNotificationChannelName: 'test');
    await AppDI.init();
  });

  /// Plays [surah] [times] times and follows it into the next surah.
  Future<void> repeatThenNext(int surah, int times) async {
    final cubit = AppDI.recitationCubit;
    final (repeat, autoNext, each) = (cubit.state.surahRepeat, cubit.state.autoNext, cubit.state.repeatEach);
    var last = '';
    final log = cubit.stream.listen((s) {
      final line = '${s.surah}:${s.current?.ayah} pass=${s.pass} playing=${s.playing}';
      if (line != last) debugPrint('AUDIO $line');
      last = line;
    });
    Future<void> until(bool Function(RecitationState s) ok, {int seconds = 60}) =>
        cubit.stream.firstWhere((s) => ok(s) && s.playing && !s.buffering).timeout(Duration(seconds: seconds));

    try {
      await cubit.setSurahRepeat(times);
      await cubit.setAutoNext(true);
      await cubit.setRepeatEach(false);
      await cubit.playSurah(surah);
      for (var pass = 2; pass <= times; pass++) {
        await until((s) => s.pass == pass && s.current?.ayah == 2);
      }
      await until((s) => s.surah == surah + 1 && s.current?.ayah == 1);
      await cubit.next();
      await until((s) => s.current?.ayah == 2, seconds: 10);
      await cubit.previous();
      await until((s) => s.current?.ayah == 1, seconds: 10);
      if (surah == 112) {
        // The next surah plays once, then moves on.
        await until((s) => s.surah == 114 && s.current?.ayah == 1);
      }
      await cubit.toggle();
      expect(cubit.state.playing, isFalse);
    } finally {
      await cubit.stop();
      await cubit.setSurahRepeat(repeat);
      await cubit.setAutoNext(autoNext);
      await cubit.setRepeatEach(each);
      await log.cancel();
    }
    debugPrint('AUDIO DONE $surah x$times');
  }

  test('Al-Kawthar x3, then the next surah', () => repeatThenNext(108, 3),
      timeout: const Timeout(Duration(minutes: 4)));
  test('Al-Ikhlas x2, then the next surah', () => repeatThenNext(112, 2),
      timeout: const Timeout(Duration(minutes: 4)));
}
