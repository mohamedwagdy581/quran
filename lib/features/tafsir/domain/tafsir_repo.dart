/// Al-Mukhtasar fi Tafsir al-Quran al-Karim, Tafsir Center for Quranic
/// Studies, as published by QuranEnc.com. Shown unmodified with its source.
abstract interface class TafsirRepo {
  static const title = 'المختصر في تفسير القرآن الكريم';
  static const author = 'مركز تفسير للدراسات القرآنية';
  static const source = 'QuranEnc.com';

  /// Tafsir of every ayah of [surah], keyed by ayah number.
  /// Downloads once, then reads from the device.
  Future<Map<int, String>> surah(int surah);
}
