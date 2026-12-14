/// Helpers for Arabic numbers and search-friendly normalisation.
abstract final class ArabicText {
  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// 123 -> ١٢٣
  static String digits(int value) => value
      .toString()
      .split('')
      .map((c) => _digits[int.parse(c)])
      .join();

  static final _diacritics = RegExp(
    '[ؐ-ًؚ-ٰٟۖ-ۭـ]',
  );

  /// Removes tashkeel/tatweel and unifies letter forms so that a user typing
  /// "الرحمن" finds "الرَّحْمَٰن" and "إن" finds "ان".
  static String normalize(String input) => input
      .replaceAll(_diacritics, '')
      .replaceAll(RegExp('[إأآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
