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

  /// A noun as it follows one, two, 3 to 10, and 11 to 99.
  static const day = ('يوم', 'يومين', 'أيام', 'يومًا');
  static const hour = ('ساعة', 'ساعتين', 'ساعات', 'ساعة');
  static const minute = ('دقيقة', 'دقيقتين', 'دقائق', 'دقيقة');
  static const page = ('صفحة', 'صفحتين', 'صفحات', 'صفحة');
  static const ayah = ('آية', 'آيتان', 'آيات', 'آية');
  static const result = ('نتيجة', 'نتيجتان', 'نتائج', 'نتيجة');
  static const time = ('مرة', 'مرتين', 'مرات', 'مرة');

  /// [n] with its [noun] in the form the number asks for: "٥ أيام", "١٥ يومًا".
  static String count(int n, (String, String, String, String) noun) {
    final (one, two, few, many) = noun;
    if (n == 1) return one;
    if (n == 2) return two;
    final form = switch (n % 100) { >= 3 && <= 10 => few, >= 11 => many, _ => n == 0 ? few : one };
    return '${digits(n)} $form';
  }

  static String days(int n) => count(n, day);
  static String minutes(int n) => count(n, minute);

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
