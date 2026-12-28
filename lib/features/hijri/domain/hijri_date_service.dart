import 'package:equatable/equatable.dart';
import 'package:hijri/hijri_calendar.dart';

import '../../../core/utils/arabic_text.dart';

/// A Hijri (Umm al-Qura) calendar date, already shifted by the user's
/// moon-sighting offset.
///
/// Immutable value type; compare with `==`. Build it with
/// [HijriDateService.today] / [HijriDateService.fromGregorian], never by hand
/// unless you know the date is valid.
class HijriDate extends Equatable {
  const HijriDate({required this.year, required this.month, required this.day});

  /// Hijri year, e.g. 1448.
  final int year;

  /// Hijri month 1..12 (1 = Muharram, 9 = Ramadan, 12 = Dhul-Hijjah).
  final int month;

  /// Day of the month 1..30.
  final int day;

  /// Arabic month name, e.g. "رجب".
  String get monthName => HijriDateService.monthName(month);

  /// "٤ رجب ١٤٤٨ هـ"
  String get formatted => '${ArabicText.digits(day)} $monthName ${ArabicText.digits(year)} هـ';

  /// "رجب ١٤٤٨ هـ" — month title without the day.
  String get monthTitle => '$monthName ${ArabicText.digits(year)} هـ';

  @override
  List<Object?> get props => [year, month, day];

  @override
  String toString() => 'HijriDate($year-$month-$day)';
}

/// Pure Hijri <-> Gregorian helpers on top of the Umm al-Qura tables of
/// `package:hijri`.
///
/// **Offset** is the user's moon-sighting correction in days (−2..2, from the
/// prayer settings). `+1` means the local Hijri date runs one day *ahead* of
/// Umm al-Qura (the month started a day earlier); `-1` one day behind.
///
/// Only the date part of any [DateTime] is used. Supported range is the one
/// of the Umm al-Qura tables, kept one year inside their edges:
/// [minYear]..[maxYear] AH (≈1938–2076 CE).
abstract final class HijriDateService {
  static const minYear = 1357;
  static const maxYear = 1499;

  static const _months = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const _gregorianMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// Indexed by [DateTime.weekday] − 1 (Monday first), Egyptian colloquial.
  static const _weekdays = ['الاتنين', 'التلات', 'الأربع', 'الخميس', 'الجمعة', 'السبت', 'الحد'];

  /// Arabic name of Hijri month [month] (1..12).
  static String monthName(int month) => _months[month - 1];

  /// Arabic name of Gregorian month [month] (1..12).
  static String gregorianMonthName(int month) => _gregorianMonths[month - 1];

  /// Egyptian weekday name of [date], e.g. "الخميس".
  static String weekdayName(DateTime date) => _weekdays[date.weekday - 1];

  /// "الخميس ١٠ ديسمبر ٢٠٢٦", or without the weekday.
  static String formatGregorian(DateTime date, {bool weekday = true}) =>
      '${weekday ? '${weekdayName(date)} ' : ''}${ArabicText.digits(date.day)} ${gregorianMonthName(date.month)} ${ArabicText.digits(date.year)}';

  /// Today's Hijri date for the local day of [now], honoring [offset].
  static HijriDate today(DateTime now, {int offset = 0}) => fromGregorian(now, offset: offset);

  /// Hijri date of the Gregorian day [date], honoring [offset].
  static HijriDate fromGregorian(DateTime date, {int offset = 0}) {
    final shifted = DateTime(date.year, date.month, date.day + offset);
    final h = HijriCalendar.fromDate(shifted);
    return HijriDate(year: h.hYear, month: h.hMonth, day: h.hDay);
  }

  /// Gregorian day (local midnight) of Hijri [hYear]/[hMonth]/[hDay],
  /// honoring [offset]. A [hDay] past the month's end rolls into the next
  /// month, like [DateTime] does.
  static DateTime gregorianOf(int hYear, int hMonth, int hDay, {int offset = 0}) {
    _checkRange(hYear, hMonth);
    final g = HijriCalendar().hijriToGregorian(hYear, hMonth, hDay);
    return DateTime(g.year, g.month, g.day - offset);
  }

  /// Number of days (29 or 30) of Hijri month [hMonth] of [hYear].
  static int daysInMonth(int hYear, int hMonth) {
    _checkRange(hYear, hMonth);
    return HijriCalendar().getDaysInMonth(hYear, hMonth);
  }

  /// Whole days from the date of [from] to the date of [to] (DST-safe).
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// "النهارده" / "بكرة" / "باقي يومين" / "باقي ٥ أيام" / "باقي ٢٣ يوم".
  static String daysLeftLabel(int days) {
    if (days <= 0) return 'النهارده';
    if (days == 1) return 'بكرة';
    if (days == 2) return 'باقي يومين';
    if (days <= 10) return 'باقي ${ArabicText.digits(days)} أيام';
    return 'باقي ${ArabicText.digits(days)} يوم';
  }

  /// Next occurrence of each [IslamicOccasion.all] on or after the day of
  /// [now], nearest first.
  static List<UpcomingOccasion> upcomingOccasions(DateTime now, {int offset = 0}) {
    final today = DateTime(now.year, now.month, now.day);
    final hToday = fromGregorian(today, offset: offset);
    final list = <UpcomingOccasion>[];
    for (final o in IslamicOccasion.all) {
      var year = hToday.year;
      var date = gregorianOf(year, o.month, o.day, offset: offset);
      if (date.isBefore(today)) {
        if (year >= maxYear) continue;
        year++;
        date = gregorianOf(year, o.month, o.day, offset: offset);
      }
      list.add(UpcomingOccasion(
        occasion: o,
        hijri: HijriDate(year: year, month: o.month, day: o.day),
        gregorian: date,
        daysLeft: daysBetween(today, date),
      ));
    }
    list.sort((a, b) => a.daysLeft.compareTo(b.daysLeft));
    return list;
  }

  static void _checkRange(int hYear, int hMonth) {
    if (hYear < minYear || hYear > maxYear || hMonth < 1 || hMonth > 12) {
      throw ArgumentError('Hijri $hYear/$hMonth is outside $minYear..$maxYear AH');
    }
  }
}

/// A fixed-date yearly Islamic occasion. Disputed dates (Isra & Mi'raj,
/// Mawlid) are intentionally not included.
class IslamicOccasion extends Equatable {
  const IslamicOccasion(this.name, this.month, this.day, {this.note});

  final String name;
  final int month;
  final int day;

  /// Optional extra line, e.g. the Tasu'a reminder for Ashura.
  final String? note;

  static const all = [
    IslamicOccasion('رأس السنة الهجرية', 1, 1),
    IslamicOccasion('عاشوراء', 1, 10, note: 'ويُستحب صيام تاسوعاء (٩ محرم) معاه'),
    IslamicOccasion('أول رمضان', 9, 1),
    IslamicOccasion('العشر الأواخر', 9, 21, note: 'تبدأ من ليلة ٢١ رمضان'),
    IslamicOccasion('عيد الفطر', 10, 1),
    IslamicOccasion('يوم عرفة', 12, 9),
    IslamicOccasion('عيد الأضحى', 12, 10),
  ];

  @override
  List<Object?> get props => [name, month, day, note];
}

/// One [IslamicOccasion] placed on the calendar.
class UpcomingOccasion extends Equatable {
  const UpcomingOccasion({required this.occasion, required this.hijri, required this.gregorian, required this.daysLeft});

  final IslamicOccasion occasion;
  final HijriDate hijri;
  final DateTime gregorian;

  /// 0 = today.
  final int daysLeft;

  String get daysLeftLabel => HijriDateService.daysLeftLabel(daysLeft);

  @override
  List<Object?> get props => [occasion, hijri, gregorian, daysLeft];
}
