import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/domain/repos/quran_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuranRepo repo;

  setUpAll(() => repo = QuranRepoImpl(QuranLocalSource()));

  test('has 114 surahs with names, counts and revelation place', () async {
    final surahs = await repo.getSurahs();
    expect(surahs, hasLength(114));
    expect(surahs.every((s) => s.nameAr.isNotEmpty), isTrue);
    expect(surahs.first.ayahCount, 7);
    expect(surahs.first.isMeccan, isTrue);
    expect(surahs[1].ayahCount, 286);
    expect(surahs[1].isMeccan, isFalse);
    expect(surahs.fold<int>(0, (n, s) => n + s.ayahCount), 6236);
    expect(surahs.last.number, 114);
  });

  test('basmala rule: every surah except 1 and 9', () async {
    final surahs = await repo.getSurahs();
    expect(surahs.where((s) => !s.showsBasmala).map((s) => s.number), [1, 9]);
  });

  test('pages cover 1..604 without gaps', () async {
    for (final p in [1, 2, 300, 604]) {
      expect(await repo.getPageAyahs(p), isNotEmpty, reason: 'page $p');
    }
    expect(await repo.getPageAyahs(605), isEmpty);
    final last = await repo.getPageAyahs(604);
    expect(last.last.surahNumber, 114);
  });

  test('30 juz, each starting where expected', () async {
    final juz = await repo.getJuzList();
    expect(juz, hasLength(30));
    expect(juz.first.surahNumber, 1);
    expect(juz[1].surahNumber, 2); // Juz 2 starts at Al-Baqarah 142
    expect(juz[1].ayahNumber, 142);
    expect(juz.last.surahNumber, 78);
  });

  test('getAyah and basmala text', () async {
    final a = await repo.getAyah(2, 255);
    expect(a!.plainText, contains('الحي القيوم'));
    expect(await repo.getAyah(1, 8), isNull);
    final basmala = await repo.basmalaText();
    final fatiha1 = (await repo.getAyah(1, 1))!.text;
    expect(basmala, isNotEmpty);
    expect(fatiha1.startsWith(basmala), isTrue);
    expect(basmala.length, lessThan(fatiha1.length));
  });

  test('search ignores tashkeel and hamza forms', () async {
    final hits = await repo.search('اعوذ برب الفلق');
    expect(hits.single.ayah.surahNumber, 113);
    expect(hits.single.surahName, isNotEmpty);
    expect(await repo.search('ا'), isEmpty);
  });

  test('search returns every match, not just the first ones', () async {
    final hits = await repo.search('الله');
    expect(hits.length, greaterThan(1000));
    expect(hits.last.ayah.surahNumber, greaterThan(100));
  });
}
