/// Every route path of the app, so screens never hard-code strings.
abstract final class AppRoutes {
  static const quran = '/quran';
  static const azkar = '/azkar';
  static const prayer = '/prayer';
  static const sebha = '/sebha';
  static const settings = '/settings';

  static const quranSearch = '/quran/search';
  static const quranBookmarks = '/quran/bookmarks';
  static const downloads = '/quran/downloads';
  static const khatma = '/quran/khatma';

  /// Reader opened at a Mushaf page.
  static String readPage(int page) => '/quran/page/$page';

  /// Reader opened at a surah, optionally focused on one ayah.
  static String read(int surah, {int? ayah}) =>
      '/quran/read/$surah${ayah == null ? '' : '?ayah=$ayah'}';
}
