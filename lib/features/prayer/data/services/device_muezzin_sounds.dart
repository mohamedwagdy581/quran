import 'dart:io';

import 'package:adhan_sound/adhan_sound.dart';
import 'package:http/http.dart' as http;

import '../../domain/models/adhan_settings.dart';
import '../../domain/models/muezzin.dart';
import '../../domain/muezzin_sounds.dart';

class DeviceMuezzinSounds implements MuezzinSounds {
  DeviceMuezzinSounds({required this.tempDir, http.Client? client}) : _client = client ?? http.Client();

  final Future<Directory> Function() tempDir;
  final http.Client _client;

  @override
  Future<String> download(Muezzin m, {void Function(double p)? onProgress}) async {
    final file = File('${(await tempDir()).path}/adhan_${m.id}.mp3');
    try {
      final res = await _client.send(http.Request('GET', m.url)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: m.url);
      final total = res.contentLength ?? m.bytes;
      final out = file.openWrite();
      var got = 0;
      try {
        await for (final chunk in res.stream.timeout(const Duration(seconds: 30))) {
          out.add(chunk);
          got += chunk.length;
          onProgress?.call((got / total).clamp(0, 1).toDouble());
        }
      } finally {
        await out.close();
      }
      if (got < total) throw HttpException('Incomplete: $got of $total', uri: m.url);
      return await AdhanSound.import(file.path);
    } finally {
      if (file.existsSync()) await file.delete();
    }
  }

  @override
  Future<bool> exists(String sound) => AdhanSound.exists(sound);

  @override
  Future<void> delete(String sound) => AdhanSound.delete(sound);

  @override
  Future<void> listen(Muezzin m, AdhanSettings settings) => m.isBundled
      ? AdhanSound.listen(resource: m.resource)
      : AdhanSound.listen(uri: settings.downloads[m.id] ?? m.url.toString());

  @override
  Future<void> stop() => AdhanSound.stop();
}
