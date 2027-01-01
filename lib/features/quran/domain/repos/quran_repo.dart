import '../models/ayah.dart';
import '../models/ayah_match.dart';
import '../models/juz.dart';
import '../models/mushaf_line.dart';
import '../models/surah.dart';
import '../models/tajweed.dart';

/// Domain contract for reading the Mushaf. Knows nothing about assets/JSON.
abstract class QuranRepo {
  static const pageCount = 604;

  Future<List<Surah>> getSurahs();

  Future<Surah> getSurah(int number);

  Future<List<Ayah>> getSurahAyahs(int surahNumber);

  /// Ayahs printed on one Madinah Mushaf page (1..604), in order.
  Future<List<Ayah>> getPageAyahs(int page);

  /// The same page, line for line as the Madinah Mushaf prints it.
  Future<List<MushafLine>> getPageLines(int page);

  /// Tajweed rules of the ayahs on one page, by `Ayah.id`.
  Future<Map<int, List<TajweedRun>>> getPageTajweed(int page);

  Future<Ayah?> getAyah(int surah, int ayah);

  Future<List<Juz>> getJuzList();

  /// The basmala in Hafs Smart glyphs (Al-Fatiha 1 without its end mark).
  Future<String> basmalaText();

  /// Every ayah that contains [query], ignoring diacritics, in mushaf order.
  Future<List<AyahMatch>> search(String query);
}
