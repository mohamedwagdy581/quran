import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/tafsir_repo.dart';

class TafsirRepoImpl implements TafsirRepo {
  TafsirRepoImpl({required this.rootDir, http.Client? client}) : _client = client ?? http.Client();

  final Future<Directory> Function() rootDir;
  final http.Client _client;
  final _memory = <int, Map<int, String>>{};

  static Uri url(int surah) => Uri.parse('https://quranenc.com/api/v1/translation/sura/arabic_mokhtasar/$surah');

  Future<File> _file(int surah) async => File('${(await rootDir()).path}/tafsir/mokhtasar_$surah.json');

  @override
  Future<Map<int, String>> surah(int surah) async {
    final cached = _memory[surah];
    if (cached != null) return cached;

    final file = await _file(surah);
    String body;
    if (file.existsSync()) {
      body = await file.readAsString();
    } else {
      final res = await _client.get(url(surah)).timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: url(surah));
      body = utf8.decode(res.bodyBytes);
      parse(body); // validate before caching
      await file.parent.create(recursive: true);
      await file.writeAsString(body, flush: true);
    }
    return _memory[surah] = parse(body);
  }

  /// QuranEnc response: `{"result":[{"aya":"1","translation":"..."}]}`.
  static Map<int, String> parse(String body) {
    final list = (jsonDecode(body) as Map<String, dynamic>)['result'] as List<dynamic>;
    return {
      for (final m in list.cast<Map<String, dynamic>>())
        int.parse('${m['aya']}'): (m['translation'] as String).trim(),
    };
  }
}
