/// Font families declared in pubspec.yaml.
abstract final class AppText {
  /// King Fahd Complex "Hafs Smart" font. The Quran text in
  /// `assets/data/quran_hafs.json` is encoded for this font only.
  static const quranFont = 'HafsSmart';

  /// Standard Unicode Quranic font, for any non-Hafs-encoded Arabic text
  /// (basmala, verses quoted in azkar).
  static const uthmaniFont = 'MeQuran';
}
