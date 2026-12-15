import 'arabic_text.dart';

/// Arabic clock times and dates, e.g. "٢:٣٩ م", "الاثنين ١٤ ديسمبر".
abstract final class ArabicTime {
  static const weekdays = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', //
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// 12-hour clock with ص/م.
  static String clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '${ArabicText.digits(h)}:${ArabicText.digits(t.minute).padLeft(2, '٠')} ${t.hour < 12 ? 'ص' : 'م'}';
  }

  static String weekday(DateTime d) => weekdays[d.weekday - 1];

  /// "الاثنين ١٤ ديسمبر".
  static String dayMonth(DateTime d) => '${weekday(d)} ${ArabicText.digits(d.day)} ${months[d.month - 1]}';

  /// "باقي ساعتين و ٥ دقايق" style countdown.
  static String left(Duration d) {
    if (d.isNegative || d.inMinutes < 1) return 'دلوقتي';
    final h = d.inHours, m = d.inMinutes % 60;
    final hs = switch (h) { 0 => '', 1 => 'ساعة', 2 => 'ساعتين', <= 10 => '${ArabicText.digits(h)} ساعات', _ => '${ArabicText.digits(h)} ساعة' };
    final ms = switch (m) { 0 => '', 1 => 'دقيقة', 2 => 'دقيقتين', <= 10 => '${ArabicText.digits(m)} دقايق', _ => '${ArabicText.digits(m)} دقيقة' };
    return 'باقي ${[hs, ms].where((s) => s.isNotEmpty).join(' و ')}';
  }
}
