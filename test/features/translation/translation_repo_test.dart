import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran/features/translation/data/translation_repo_impl.dart';
import 'package:quran/features/translation/domain/translation.dart';

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('translation'));
  tearDown(() => tmp.delete(recursive: true));

  const first = 'Say, “He is Allah, the One[1];';
  const note = '[1] He is Alone, without a partner.\n';
  final body = jsonEncode({
    'result': [
      {'sura': '112', 'aya': '1', 'translation': first, 'footnotes': note},
      {'sura': '112', 'aya': '2', 'translation': 'Allah, the Eternal Refuge.', 'footnotes': null},
    ],
  });
  http.Response ok(String s) => http.Response.bytes(utf8.encode(s), 200);
  TranslationRepoImpl repo(Future<http.Response> Function(http.Request) reply) =>
      TranslationRepoImpl(rootDir: () async => tmp, client: MockClient(reply));
  List<String> files() {
    final dir = Directory('${tmp.path}/translations');
    return dir.existsSync() ? [for (final f in dir.listSync()) f.uri.pathSegments.last] : [];
  }

  test('credit names the source, the title and the version', () {
    expect(Translation.english.credit,
        'Source: QuranEnc.com — English Translation - Rowwad Translation Center (version 1.0.22)');
  });

  test('downloads once, keeps text and footnotes unchanged, then reads from disk', () async {
    Uri? asked;
    final got = await repo((r) async {
      asked = r.url;
      return ok(body);
    }).surah(Translation.english, 112);
    expect(asked.toString(), 'https://quranenc.com/api/v1/translation/sura/english_rwwad/112');
    expect(got[1]!.text, first);
    expect(got[1]!.footnotes, note);
    expect(got[2]!.footnotes, '');

    final offline = await repo((_) async => throw const SocketException('x')).surah(Translation.english, 112);
    expect(offline[1]!.text, first);
  });

  test('a file of another version is not used, and goes away after the new one is saved', () async {
    final old = File('${tmp.path}/translations/english_rwwad_1.0.1_112.json');
    final otherSurah = File('${tmp.path}/translations/english_rwwad_1.0.1_12.json');
    await old.create(recursive: true);
    await old.writeAsString(body.replaceAll('Say', 'OLD'));
    await otherSurah.writeAsString(body);

    await expectLater(
      repo((_) async => throw const SocketException('x')).surah(Translation.english, 112),
      throwsA(isA<SocketException>()),
    );
    expect(old.existsSync(), isTrue);

    final got = await repo((_) async => ok(body)).surah(Translation.english, 112);
    expect(got[1]!.text, first);
    expect(files(), unorderedEquals(['english_rwwad_1.0.22_112.json', 'english_rwwad_1.0.1_12.json']));
  });

  test('a bad answer throws and caches nothing', () async {
    for (final res in [http.Response('', 503), ok('<html>login</html>'), ok('{"result":[]}')]) {
      await expectLater(repo((_) async => res).surah(Translation.french, 1), throwsA(anything));
      expect(files(), isEmpty);
    }
  });

  test('a damaged file on disk is downloaded again', () async {
    final file = File('${tmp.path}/translations/english_rwwad_1.0.22_112.json');
    await file.create(recursive: true);
    await file.writeAsString('{"result":[{"aya"');
    final got = await repo((_) async => ok(body)).surah(Translation.english, 112);
    expect(got[1]!.text, first);
  });
}
