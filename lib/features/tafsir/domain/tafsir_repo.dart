/// Al-Mukhtasar fi Tafsir al-Quran al-Karim, Tafsir Center for Quranic
/// Studies, as published by QuranEnc.com. Shown unmodified with its source.
abstract interface class TafsirRepo {
  static const title = 'المختصر في تفسير القرآن الكريم';
  static const author = 'مركز تفسير للدراسات القرآنية';
  static const source = 'QuranEnc.com';

  /// Version shown on https://quranenc.com/en/browse/arabic_mokhtasar; QuranEnc
  /// asks for it next to the source. Re-check before every release.
  static const version = '1.0.0';

  /// Tafsir of every ayah of [surah], keyed by ayah number.
  /// Downloads once, then reads from the device.
  Future<Map<int, String>> surah(int surah);
}
