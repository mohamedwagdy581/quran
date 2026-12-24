import '../models/reciter.dart';

/// Progress of a surah download: [done] of [total] ayah files.
typedef DownloadProgress = ({int done, int total});

abstract interface class RecitationRepo {
  Reciter get reciter;
  Future<void> setReciter(Reciter reciter);

  /// Times the chosen surah is played; 0 = endless.
  int get surahRepeat;
  Future<void> setSurahRepeat(int times);

  /// Continue to the next surah when one ends.
  bool get autoNext;
  Future<void> setAutoNext(bool on);

  /// Repeat the surahs that follow too, not only the chosen one.
  bool get repeatEach;
  Future<void> setRepeatEach(bool on);

  /// Local file if the ayah was downloaded, otherwise the online address.
  Future<Uri> ayahUri(Reciter reciter, int surah, int ayah);

  /// Surahs fully downloaded for [reciter].
  Set<int> downloadedSurahs(Reciter reciter);

  /// Downloads every ayah of [surah]; files already on disk are skipped.
  /// Throws if any file fails, leaving finished files for the next try.
  Future<void> downloadSurah(
    Reciter reciter,
    int surah,
    int ayahCount, {
    void Function(DownloadProgress p)? onProgress,
    bool Function()? isCancelled,
  });

  Future<void> deleteSurah(Reciter reciter, int surah);

  /// Bytes used by downloads of [reciter], or all reciters when null.
  Future<int> usedBytes([Reciter? reciter]);
}
