import '../../../core/routing/app_routes.dart';
import '../../../core/utils/arabic_text.dart';
import '../../hijri/domain/hijri_date_service.dart';
import 'seasonal_alert.dart';

/// Groups of voluntary fasts the user can be reminded of.
enum FastingKind {
  mondayThursday('الاثنين والخميس', 'كل أسبوع'),
  whiteDays('الأيام البيض', '١٣ و١٤ و١٥ من كل شهر هجري'),
  ashuraArafah('عاشوراء وعرفة', '٩ و١٠ محرم، و٩ ذو الحجة'),
  shawwal('ستة شوال', 'تنبيهان: بعد العيد، وفي آخر الشهر');

  const FastingKind(this.label, this.hint);
  final String label, hint;
}

/// Reminders on the evening before each voluntary fast.
abstract final class FastingPlanner {
  static const _shawwalTitle = 'ستة من شوال';
  static const _shawwalNudge = 'إن بقيت عليك أيام من الستة، فقد قارب الشهر على الانتهاء';

  /// Days with no voluntary fast: Ramadan, Eid al-Fitr, Eid al-Adha and tashreeq.
  /// 2 Shawwal too: it is Eid where Ramadan was completed to 30 days.
  static bool isExcluded(HijriDate d) =>
      d.month == 9 || (d.month == 10 && d.day <= 2) || (d.month == 12 && d.day >= 10 && d.day <= 13);

  /// Before this hour a time is part of the fasting day's own night.
  static const _dawnHour = 4;

  /// Soonest first, at most one per evening. [offset] is the moon-sighting offset.
  static List<SeasonalAlert> plan({
    required DateTime now,
    required Set<FastingKind> kinds,
    required int hour,
    required int minute,
    int offset = 0,
    int days = 60,
  }) {
    final out = <SeasonalAlert>[];
    if (kinds.isEmpty) return out;
    for (var i = 0; i < days; i++) {
      final at = DateTime(now.year, now.month, now.day + i, hour, minute);
      if (!at.isAfter(now)) continue;
      final sameDay = hour < _dawnHour;
      final day = DateTime(now.year, now.month, now.day + i + (sameDay ? 0 : 1));
      final when = sameDay ? 'اليوم' : 'غدًا';
      final h = HijriDateService.fromGregorian(day, offset: offset);
      if (isExcluded(h)) continue;
      final reasons = [for (final k in FastingKind.values.where(kinds.contains)) ?_reason(k, day, h)];
      if (reasons.isEmpty) continue;
      out.add(reasons.length == 1 && reasons.single == _shawwalTitle
          ? SeasonalAlert(
              at: at,
              title: _shawwalTitle,
              body: h.day == 3 ? 'يمكنك بدء صيام الستة $when إن شاء الله' : _shawwalNudge,
              route: AppRoutes.hijri,
            )
          : SeasonalAlert(
              at: at,
              title: 'صيام سنة $when 🌙',
              body: '${reasons.join(' و')} — '
                  '${reasons.contains(_shawwalTitle) && h.day == 20 ? _shawwalNudge : 'لا تنسَ السحور'}',
              route: AppRoutes.hijri,
            ));
    }
    return out;
  }

  static String? _reason(FastingKind kind, DateTime day, HijriDate h) => switch (kind) {
        FastingKind.mondayThursday when day.weekday == DateTime.monday || day.weekday == DateTime.thursday =>
          HijriDateService.weekdayName(day),
        FastingKind.whiteDays when h.day >= 13 && h.day <= 15 =>
          'الأيام البيض (${ArabicText.digits(h.day)} ${h.monthName})',
        FastingKind.ashuraArafah when h.month == 1 && h.day == 9 => 'تاسوعاء',
        FastingKind.ashuraArafah when h.month == 1 && h.day == 10 => 'عاشوراء',
        FastingKind.ashuraArafah when h.month == 12 && h.day == 9 => 'يوم عرفة',
        FastingKind.shawwal when h.month == 10 && (h.day == 3 || h.day == 20) => _shawwalTitle,
        _ => null,
      };
}
