import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_match.dart';
import '../../domain/models/juz.dart';
import '../../domain/models/mushaf_line.dart';
import '../../domain/models/surah.dart';
import '../../domain/models/tajweed.dart';
import '../../domain/repos/quran_repo.dart';
import '../datasources/mushaf_lines_source.dart';
import '../datasources/quran_local_source.dart';
import '../datasources/tajweed_local_source.dart';

class QuranRepoImpl implements QuranRepo {
  QuranRepoImpl(this._source, {TajweedLocalSource? tajweed, MushafLinesSource? lines})
      : _tajweed = tajweed ?? TajweedLocalSource(),
        _lines = lines ?? MushafLinesSource();

  final QuranLocalSource _source;
  final TajweedLocalSource _tajweed;
  final MushafLinesSource _lines;
  Future<_Index>? _index;

  /// Madani surahs per the Madinah Mushaf (King Fahd Complex) headers.
  static const _madani = {
    2, 3, 4, 5, 8, 9, 13, 22, 24, 33, 47, 48, 49, 55, 57, 58, 59, 60, //
    61, 62, 63, 64, 65, 66, 76, 98, 99, 110,
  };

  Future<_Index> _get() => _index ??= _source.load().then(_build);

  static _Index _build(QuranData data) {
    final bySurah = <int, List<Ayah>>{};
    final byPage = <int, List<Ayah>>{};
    for (final a in data.ayahs) {
      (bySurah[a.surahNumber] ??= []).add(a);
      (byPage[a.page] ??= []).add(a);
    }
    final surahs = [
      for (final e in bySurah.entries)
        Surah(
          number: e.key,
          nameAr: data.names[e.key]!,
          nameEn: data.namesEn[e.key]!,
          ayahCount: e.value.length,
          startPage: e.value.first.page,
          juz: e.value.first.juz,
          isMeccan: !_madani.contains(e.key),
        ),
    ];
    return _Index(data.ayahs, surahs, bySurah, byPage);
  }

  @override
  Future<List<Surah>> getSurahs() async => (await _get()).surahs;

  @override
  Future<Surah> getSurah(int number) async => (await _get()).surahs[number - 1];

  @override
  Future<List<Ayah>> getSurahAyahs(int surahNumber) async =>
      (await _get()).bySurah[surahNumber] ?? const [];

  @override
  Future<List<Ayah>> getPageAyahs(int page) async => (await _get()).byPage[page] ?? const [];

  @override
  Future<List<MushafLine>> getPageLines(int page) async =>
      MushafLine.layOut(await getPageAyahs(page), await _lines.ofPage(page));

  @override
  Future<Map<int, List<TajweedRun>>> getPageTajweed(int page) async =>
      {for (final a in await getPageAyahs(page)) a.id: await _tajweed.ofAyah(a.id)};

  @override
  Future<Ayah?> getAyah(int surah, int ayah) async {
    final list = (await _get()).bySurah[surah];
    if (list == null || ayah < 1 || ayah > list.length) return null;
    return list[ayah - 1];
  }

  @override
  Future<String> basmalaText() async {
    final first = (await _get()).bySurah[1]!.first.text;
    // The last glyph group is the ayah-end mark "١".
    final i = first.lastIndexOf(' ');
    return i > 0 ? first.substring(0, i).trim() : first;
  }

  @override
  Future<List<Juz>> getJuzList() async {
    final index = await _get();
    if (index.juz != null) return index.juz!;
    final result = <Juz>[];
    var current = 0;
    for (final a in index.ayahs) {
      if (a.juz == current) continue;
      current = a.juz;
      result.add(Juz(
        number: a.juz,
        surahNumber: a.surahNumber,
        surahName: index.surahs[a.surahNumber - 1].nameAr,
        ayahNumber: a.number,
        page: a.page,
        openingText: a.plainText.split(' ').take(4).join(' '),
      ));
    }
    return index.juz = result;
  }

  @override
  Future<List<AyahMatch>> search(String query, {int limit = 300}) async {
    final q = ArabicText.normalize(query);
    if (q.length < 2) return const [];
    final index = await _get();
    final normalized =
        index.normalized ??= [for (final a in index.ayahs) ArabicText.normalize(a.plainText)];
    final matches = <AyahMatch>[];
    for (var i = 0; i < index.ayahs.length && matches.length < limit; i++) {
      if (!normalized[i].contains(q)) continue;
      final a = index.ayahs[i];
      matches.add(AyahMatch(ayah: a, surahName: index.surahs[a.surahNumber - 1].nameAr));
    }
    return matches;
  }
}

class _Index {
  _Index(this.ayahs, this.surahs, this.bySurah, this.byPage);

  final List<Ayah> ayahs;
  final List<Surah> surahs;
  final Map<int, List<Ayah>> bySurah;
  final Map<int, List<Ayah>> byPage;
  List<Juz>? juz;
  List<String>? normalized;
}
