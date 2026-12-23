import 'models/adhan_settings.dart';

/// The user's own adhan file.
abstract interface class AdhanSoundPicker {
  /// Whether this OS version can play a picked file (Android 10+, iOS).
  Future<bool> isSupported();

  /// Null when the user cancels; throws if the file is not usable audio.
  Future<CustomAdhan?> pick();

  Future<bool> exists(CustomAdhan sound);
  Future<void> delete(CustomAdhan sound);
}
