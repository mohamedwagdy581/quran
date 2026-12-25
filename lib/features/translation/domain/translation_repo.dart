import 'translation.dart';

abstract interface class TranslationRepo {
  /// Translation of every ayah in [surah], keyed by ayah number. Downloads the
  /// surah the first time, then reads it from disk.
  Future<Map<int, AyahTranslation>> surah(Translation translation, int surah);
}
