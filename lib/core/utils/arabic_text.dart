/// Helpers for Arabic numbers and search-friendly normalisation.
abstract final class ArabicText {
  static const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

  /// 123 -> ١٢٣
  static String digits(int value) => value
      .toString()
      .split('')
      .map((c) => _digits[int.parse(c)])
      .join();

  /// Reads a number typed with Arabic, Persian or Latin digits; null if it is
  /// anything else.
  static int? parseInt(String input) => int.tryParse(input.trim().replaceAllMapped(
        RegExp('[٠-٩۰-۹]'),
        (m) => '${m[0]!.codeUnitAt(0) & 0xF}',
      ));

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
