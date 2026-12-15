/// Parsing and formatting of decimal numbers with Arabic-Indic digits.
abstract final class ArabicNumber {
  static const _arabic = '٠١٢٣٤٥٦٧٨٩';
  static const _persian = '۰۱۲۳۴۵۶۷۸۹';

  /// Arabic thousands separator.
  static const thousandsSep = '٬';

  /// Arabic decimal separator.
  static const decimalSep = '٫';

  /// Parses user input in Western (`1,234.5`) or Arabic-Indic (`١٬٢٣٤٫٥`)
  /// digits. Thousands separators (`,` `٬` `،` spaces) are ignored; `.` and
  /// `٫` are the decimal point. Empty, invalid or negative input gives 0.
  static double parse(String input) {
    final buf = StringBuffer();
    for (final ch in input.trim().split('')) {
      final a = _arabic.indexOf(ch);
      final p = _persian.indexOf(ch);
      if (a >= 0) {
        buf.write(a);
      } else if (p >= 0) {
        buf.write(p);
      } else if (ch == decimalSep || ch == '.') {
        buf.write('.');
      } else if (ch == ',' || ch == thousandsSep || ch == '،' || ch == ' ' || ch == ' ') {
        continue;
      } else {
        buf.write(ch);
      }
    }
    final v = double.tryParse(buf.toString());
    if (v == null || v.isNaN || v.isInfinite || v < 0) return 0;
    return v;
  }

  /// `1234567.891` -> `١٬٢٣٤٬٥٦٧٫٨٩` (at most [maxDecimals] decimals,
  /// trailing zeros dropped).
  static String format(double value, {int maxDecimals = 2}) {
    final negative = value < 0;
    var fixed = value.abs().toStringAsFixed(maxDecimals);
    var intPart = fixed;
    var frac = '';
    final dot = fixed.indexOf('.');
    if (dot >= 0) {
      intPart = fixed.substring(0, dot);
      frac = fixed.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '');
    }
    final grouped = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) grouped.write(thousandsSep);
      grouped.write(intPart[i]);
    }
    fixed = frac.isEmpty ? grouped.toString() : '$grouped$decimalSep$frac';
    final out = fixed.split('').map((c) {
      final d = int.tryParse(c);
      return d == null ? c : _arabic[d];
    }).join();
    return negative && out != '٠' ? '-$out' : out;
  }
}
