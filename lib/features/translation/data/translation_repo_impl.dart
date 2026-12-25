import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../domain/translation.dart';
import '../domain/translation_repo.dart';

class TranslationRepoImpl implements TranslationRepo {
  TranslationRepoImpl({required this.rootDir, http.Client? client}) : _client = client ?? http.Client();

  final Future<Directory> Function() rootDir;
  final http.Client _client;
  final _memory = <(Translation, int), Map<int, AyahTranslation>>{};

  static Uri url(Translation t, int surah) =>
      Uri.parse('https://quranenc.com/api/v1/translation/sura/${t.key}/$surah');

  @override
  Future<Map<int, AyahTranslation>> surah(Translation t, int surah) async =>
      _memory[(t, surah)] ??= await _fromDisk(t, surah) ?? await _download(t, surah);

  // The version is part of the name, so a new version is downloaded afresh.
  Future<File> _file(Translation t, int surah) async =>
      File('${(await rootDir()).path}/translations/${t.key}_${t.version}_$surah.json');

  Future<Map<int, AyahTranslation>?> _fromDisk(Translation t, int surah) async {
    final file = await _file(t, surah);
    if (!file.existsSync()) return null;
    try {
      return parse(await file.readAsString());
    } catch (_) {
      return null; // Damaged file: download it again.
    }
  }

  Future<Map<int, AyahTranslation>> _download(Translation t, int surah) async {
    final res = await _client.get(url(t, surah)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: url(t, surah));
    final body = utf8.decode(res.bodyBytes);
    final ayahs = parse(body); // validate before caching
    final file = await _file(t, surah);
    await file.parent.create(recursive: true);
    await file.writeAsString(body, flush: true);
    await _deleteOtherVersions(t, surah, keep: file);
    return ayahs;
  }

  Future<void> _deleteOtherVersions(Translation t, int surah, {required File keep}) async {
    final kept = keep.uri.pathSegments.last;
    await for (final f in keep.parent.list()) {
      final name = f.uri.pathSegments.last;
      if (name != kept && name.startsWith('${t.key}_') && name.endsWith('_$surah.json')) await f.delete();
    }
  }

  /// QuranEnc response: `{"result":[{"aya":"1","translation":"...","footnotes":"..."}]}`.
  static Map<int, AyahTranslation> parse(String body) {
    final list = (jsonDecode(body) as Map<String, dynamic>)['result'] as List<dynamic>;
    if (list.isEmpty) throw const FormatException('Empty translation');
    return {
      for (final m in list.cast<Map<String, dynamic>>())
        int.parse('${m['aya']}'): AyahTranslation(m['translation'] as String, m['footnotes'] as String? ?? ''),
    };
  }
}
