import '../../../core/utils/arabic_text.dart';
import '../../../core/utils/arabic_time.dart';
import '../../khatma/domain/khatma_plan.dart';
import '../../prayer/domain/models/calc_settings.dart';
import '../../prayer/domain/models/prayer.dart';
import '../../prayer/domain/models/prayer_location.dart';
import '../../prayer/domain/prayer_calculator.dart';

/// Data the native home-screen widgets read. Everything is pre-formatted in
/// Arabic here so the Kotlin/Swift side only picks and shows strings.
abstract final class WidgetPayloads {
  /// Days of prayer times sent ahead, so the widget keeps working
  /// while the app stays closed.
  static const prayerDays = 7;

  /// `{"city": "...", "items": [{"name","time","at","day"}...]}`, sorted by
  /// time. The widget shows the first item whose `at` (epoch ms) is ahead,
  /// and the other items of the same `day`.
  static Map<String, Object> prayer(DateTime now, PrayerLocation loc, CalcSettings calc) {
    final items = <Map<String, Object>>[];
    for (var i = 0; i < prayerDays; i++) {
      final date = DateTime(now.year, now.month, now.day + i);
      final day = PrayerCalculator.day(date, loc, calc);
      for (final p in Prayer.values) {
        final at = day[p];
        items.add({
          'name': p.labelOn(date),
          'time': ArabicTime.clock(at),
          'at': at.millisecondsSinceEpoch,
          'day': i,
          'adhan': p.hasAdhan,
        });
      }
    }
    return {'city': loc.name, 'items': items};
  }

  /// Today's khatma wird, or an invitation to start one.
  static Map<String, Object> wird(KhatmaPlan? plan, String Function(int page) surahOfPage) {
    if (plan == null) {
      return {'title': 'ختمة القرآن', 'line': 'ابدأ ختمة', 'sub': 'اختر المدة ليُقسَّم المصحف إلى أوراد يومية', 'progress': 0};
    }
    if (plan.finished) {
      return {
        'title': 'ختمت القرآن 🎉',
        'line': 'تقبّل الله منك',
        'sub': 'ابدأ ختمة جديدة',
        'progress': 100,
      };
    }
    final day = plan.nextDay;
    final p = plan.pagesOf(day);
    return {
      'title': 'ورد اليوم',
      'line': 'صفحة ${ArabicText.digits(p.from)}–${ArabicText.digits(p.to)}',
      'sub': 'من ${surahOfPage(p.from)} · أتممت ${ArabicText.digits(plan.done.length)} من ${ArabicText.digits(plan.days)}',
      'progress': (plan.progress * 100).round(),
    };
  }
}
