import 'package:flutter/services.dart';

/// Picks an audio file and prepares it as a notification sound.
///
/// Android: copied to the shared `Alarms/Warif` folder, [PickedSound.sound] is
/// its content URI. iOS: first 29 s converted to `Library/Sounds/<sound>`.
abstract final class AdhanSound {
  static const _channel = MethodChannel('warif/adhan_sound');

  /// Android 10+ and iOS.
  static Future<bool> isSupported() async => await _channel.invokeMethod<bool>('isSupported') ?? false;

  /// Null when the user cancels. Throws [PlatformException] for a bad file.
  static Future<PickedSound?> pick() async {
    final m = await _channel.invokeMapMethod<String, Object?>('pick');
    return m == null ? null : (sound: m['sound']! as String, name: m['name']! as String);
  }

  /// Android 10+: copies the audio file at [path] like [pick] does and
  /// returns its content URI.
  static Future<String> import(String path) async =>
      (await _channel.invokeMethod<String>('import', {'path': path}))!;

  /// Android: plays a [uri] (content or https) or a raw [resource]. Completes
  /// when it ends or [stop] is called.
  static Future<void> listen({String? uri, String? resource}) =>
      _channel.invokeMethod<void>('listen', {'uri': uri, 'resource': resource});

  static Future<void> stop() => _channel.invokeMethod<void>('stop');

  static Future<bool> exists(String sound) async =>
      await _channel.invokeMethod<bool>('exists', {'sound': sound}) ?? false;

  static Future<void> delete(String sound) => _channel.invokeMethod<void>('delete', {'sound': sound});
}

typedef PickedSound = ({String sound, String name});
