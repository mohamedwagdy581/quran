import 'arabic_text.dart';

/// Short Egyptian-Arabic "time ago" label, e.g. "من ساعتين".
abstract final class RelativeTime {
  static String ago(DateTime t, {DateTime? now}) {
    final d = (now ?? DateTime.now()).difference(t);
    if (d.inMinutes < 1) return 'دلوقتي';
    if (d.inMinutes < 60) return 'من ${_n(d.inMinutes, 'دقيقة', 'دقيقتين', 'دقايق')}';
    if (d.inHours < 24) return 'من ${_n(d.inHours, 'ساعة', 'ساعتين', 'ساعات')}';
    if (d.inDays == 1) return 'امبارح';
    return 'من ${_n(d.inDays, 'يوم', 'يومين', 'أيام')}';
  }

  static String _n(int n, String one, String two, String few) => switch (n) {
        1 => one,
        2 => two,
        <= 10 => '${ArabicText.digits(n)} $few',
        _ => '${ArabicText.digits(n)} $one',
      };
}
