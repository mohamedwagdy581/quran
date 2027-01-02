import 'arabic_text.dart';

/// Short "time ago" label, e.g. "قبل ساعتين".
abstract final class RelativeTime {
  static String ago(DateTime t, {DateTime? now}) {
    final d = (now ?? DateTime.now()).difference(t);
    if (d.inMinutes < 1) return 'الآن';
    if (d.inMinutes < 60) return 'قبل ${ArabicText.minutes(d.inMinutes)}';
    if (d.inHours < 24) return 'قبل ${ArabicText.count(d.inHours, ArabicText.hour)}';
    if (d.inDays == 1) return 'أمس';
    return 'قبل ${ArabicText.days(d.inDays)}';
  }
}
