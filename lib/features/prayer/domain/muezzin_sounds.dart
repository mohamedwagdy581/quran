import 'models/adhan_settings.dart';
import 'models/muezzin.dart';

/// Downloads and plays the muezzins' recordings.
abstract interface class MuezzinSounds {
  /// Saves the recording unmodified and returns the sound the OS plays.
  /// [onProgress] goes from 0 to 1. Throws if it fails.
  Future<String> download(Muezzin m, {void Function(double p)? onProgress});

  Future<bool> exists(String sound);
  Future<void> delete(String sound);

  /// Plays [m], from the internet unless it is on the phone. Completes when
  /// it ends or [stop] is called; throws if it cannot be played.
  Future<void> listen(Muezzin m, AdhanSettings settings);
  Future<void> stop();
}
