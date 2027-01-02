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

  /// Countdown such as "بعد ساعتين و٥ دقائق".
  static String left(Duration d) {
    if (d.isNegative || d.inMinutes < 1) return 'الآن';
    final h = d.inHours, m = d.inMinutes % 60;
    return 'بعد ${[if (h > 0) ArabicText.count(h, ArabicText.hour), if (m > 0) ArabicText.minutes(m)].join(' و')}';
  }
}
