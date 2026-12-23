import 'package:adhan_sound/adhan_sound.dart';

import '../../domain/adhan_sound_picker.dart';
import '../../domain/models/adhan_settings.dart';

class DeviceAdhanSoundPicker implements AdhanSoundPicker {
  const DeviceAdhanSoundPicker();

  @override
  Future<bool> isSupported() => AdhanSound.isSupported();

  @override
  Future<CustomAdhan?> pick() async {
    final p = await AdhanSound.pick();
    return p == null ? null : CustomAdhan(sound: p.sound, name: p.name);
  }

  @override
  Future<bool> exists(CustomAdhan sound) => AdhanSound.exists(sound.sound);

  @override
  Future<void> delete(CustomAdhan sound) => AdhanSound.delete(sound.sound);
}
