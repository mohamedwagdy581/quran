import 'package:equatable/equatable.dart';

import '../../../core/utils/arabic_text.dart';
import 'hijri_date_service.dart';

/// One day cell of the month grid.
class HijriDayCell extends Equatable {
  const HijriDayCell({required this.day, required this.gregorian, required this.isToday});

  final int day;
  final DateTime gregorian;
  final bool isToday;

  /// 13–15: الأيام البيض.
  bool get isWhiteDay => day >= 13 && day <= 15;

  /// Monday / Thursday (sunnah fasting).
  bool get isMondayOrThursday => gregorian.weekday == DateTime.monday || gregorian.weekday == DateTime.thursday;

  @override
  List<Object?> get props => [day, gregorian, isToday];
}

/// A Hijri month laid out on a Saturday-first week grid.
class HijriMonth extends Equatable {
  const HijriMonth({required this.year, required this.month, required this.leadingBlanks, required this.days});

  /// Builds [year]/[month], marking the cell equal to [today] (if any).
  factory HijriMonth.build(int year, int month, {required HijriDate today, int offset = 0}) {
    final length = HijriDateService.daysInMonth(year, month);
    final first = HijriDateService.gregorianOf(year, month, 1, offset: offset);
    return HijriMonth(
      year: year,
      month: month,
      // Saturday = 0 ... Friday = 6.
      leadingBlanks: (first.weekday - DateTime.saturday) % 7,
      days: [
        for (var d = 1; d <= length; d++)
          HijriDayCell(
            day: d,
            gregorian: DateTime(first.year, first.month, first.day + d - 1),
            isToday: today.year == year && today.month == month && today.day == d,
          ),
      ],
    );
  }

  final int year;
  final int month;

  /// Empty cells before day 1 in a Saturday-first week.
  final int leadingBlanks;
  final List<HijriDayCell> days;

  /// "رجب ١٤٤٨ هـ"
  String get title => HijriDate(year: year, month: month, day: 1).monthTitle;

  /// Gregorian month(s) the Hijri month spans:
  /// "ديسمبر ٢٠٢٦ · يناير ٢٠٢٧", or "نوفمبر · ديسمبر ٢٠٢٦" within one year.
  String get gregorianSpan {
    final a = days.first.gregorian;
    final b = days.last.gregorian;
    String name(DateTime d) => HijriDateService.gregorianMonthName(d.month);
    final yb = ArabicText.digits(b.year);
    if (a.month == b.month && a.year == b.year) return '${name(a)} $yb';
    if (a.year == b.year) return '${name(a)} · ${name(b)} $yb';
    return '${name(a)} ${ArabicText.digits(a.year)} · ${name(b)} $yb';
  }

  @override
  List<Object?> get props => [year, month, leadingBlanks, days];
}
