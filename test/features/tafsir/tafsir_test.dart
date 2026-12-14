import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran/features/tafsir/data/tafsir_repo_impl.dart';

void main() {
  late Directory tmp;
  setUp(() async => tmp = await Directory.systemTemp.createTemp('tafsir'));
  tearDown(() => tmp.delete(recursive: true));

  final body = jsonEncode({
    'result': [
      {'id': '1', 'sura': '1', 'aya': '1', 'arabic_text': '...', 'translation': ' تفسير الأولى '},
      {'id': '2', 'sura': '1', 'aya': '2', 'arabic_text': '...', 'translation': 'تفسير الثانية'},
    ],
  });

  test('downloads once from QuranEnc, then reads from disk', () async {
    var calls = 0;
    Uri? asked;
    final client = MockClient((req) async {
      calls++;
      asked = req.url;
      return http.Response.bytes(utf8.encode(body), 200);
    });
    final repo = TafsirRepoImpl(rootDir: () async => tmp, client: client);
    final t = await repo.surah(1);
    expect(t[1], 'تفسير الأولى');
    expect(asked.toString(), 'https://quranenc.com/api/v1/translation/sura/arabic_mokhtasar/1');

    final offline = TafsirRepoImpl(rootDir: () async => tmp, client: MockClient((_) async => throw const SocketException('x')));
    expect((await offline.surah(1))[2], 'تفسير الثانية');
    expect(calls, 1);
  });

  test('server error is reported and nothing is cached', () async {
    final repo = TafsirRepoImpl(rootDir: () async => tmp, client: MockClient((_) async => http.Response('', 503)));
    await expectLater(repo.surah(2), throwsA(isA<HttpException>()));
    expect(Directory('${tmp.path}/tafsir').existsSync(), isFalse);
  });
}
