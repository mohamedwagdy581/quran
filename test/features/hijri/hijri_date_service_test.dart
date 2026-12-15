import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/hijri/domain/hijri_date_service.dart';
import 'package:quran/features/hijri/domain/hijri_month.dart';

void main() {
  group('today', () {
    test('2026-12-15 is 6 Rajab 1448 (Umm al-Qura)', () {
      final h = HijriDateService.today(DateTime(2026, 12, 15, 23, 59));
      expect(h, const HijriDate(year: 1448, month: 7, day: 6));
      expect(h.monthName, 'رجب');
      expect(h.formatted, '٦ رجب ١٤٤٨ هـ');
      expect(h.monthTitle, 'رجب ١٤٤٨ هـ');
    });

    test('offset ±1 shifts the day, across month boundaries too', () {
      final now = DateTime(2026, 12, 15);
      expect(HijriDateService.today(now, offset: 1).day, 7);
      expect(HijriDateService.today(now, offset: -1).day, 5);
      // 1 Rajab 1448 = 2026-12-10; one day behind it is the last day of
      // Jumada al-Akhirah, which has 29 days in 1448.
      expect(HijriDateService.today(DateTime(2026, 12, 10), offset: -1),
          const HijriDate(year: 1448, month: 6, day: 29));
      expect(HijriDateService.today(DateTime(2026, 12, 9), offset: 1),
          const HijriDate(year: 1448, month: 7, day: 1));
    });
  });

  test('month lengths (1448)', () {
    expect(HijriDateService.daysInMonth(1448, 6), 29);
    expect(HijriDateService.daysInMonth(1448, 7), 30);
    expect(HijriDateService.daysInMonth(1448, 9), 29);
    expect(HijriDateService.daysInMonth(1448, 12), 30);
    for (var y = 1440; y <= 1460; y++) {
      for (var m = 1; m <= 12; m++) {
        expect(HijriDateService.daysInMonth(y, m), anyOf(29, 30), reason: '$y/$m');
      }
    }
    expect(() => HijriDateService.daysInMonth(1600, 1), throwsArgumentError);
  });

  test('gregorianOf honours the offset', () {
    expect(HijriDateService.gregorianOf(1448, 7, 1), DateTime(2026, 12, 10));
    expect(HijriDateService.gregorianOf(1448, 9, 1), DateTime(2027, 2, 8));
    expect(HijriDateService.gregorianOf(1448, 7, 1, offset: 1), DateTime(2026, 12, 9));
    expect(HijriDateService.gregorianOf(1448, 7, 1, offset: -1), DateTime(2026, 12, 11));
  });

  test('gregorianOf / fromGregorian round trip for every day and offset', () {
    for (final offset in [-2, -1, 0, 1, 2]) {
      for (var y = 1446; y <= 1450; y++) {
        for (var m = 1; m <= 12; m++) {
          for (var d = 1; d <= HijriDateService.daysInMonth(y, m); d++) {
            final g = HijriDateService.gregorianOf(y, m, d, offset: offset);
            expect(HijriDateService.fromGregorian(g, offset: offset), HijriDate(year: y, month: m, day: d),
                reason: '$y/$m/$d offset $offset');
          }
        }
      }
    }
  });

  group('upcoming occasions', () {
    test('sorted nearest first, excludes disputed dates', () {
      final list = HijriDateService.upcomingOccasions(DateTime(2026, 12, 15));
      final days = list.map((o) => o.daysLeft).toList();
      expect(days, [...days]..sort());
      expect(list.first.occasion.name, 'أول رمضان');
      expect(list.first.gregorian, DateTime(2027, 2, 8));
      expect(list.first.daysLeft, 55);
      expect(list.map((o) => o.occasion.name), isNot(contains('الإسراء والمعراج')));
      expect(list, hasLength(IslamicOccasion.all.length));
    });

    test('rolls into next Hijri year after Eid al-Adha', () {
      // 2027-05-20 = 14 Dhul-Hijjah 1448.
      final list = HijriDateService.upcomingOccasions(DateTime(2027, 5, 20));
      expect(list.first.occasion.name, 'رأس السنة الهجرية');
      expect(list.first.hijri, const HijriDate(year: 1449, month: 1, day: 1));
      expect(list[1].occasion.name, 'عاشوراء');
      final arafa = list.firstWhere((o) => o.occasion.name == 'يوم عرفة');
      expect(arafa.hijri.year, 1449);
      expect(list.last.occasion.name, 'عيد الأضحى');
    });

    test('today and tomorrow labels', () {
      // 9 Dhul-Hijjah 1448 = 2027-05-15.
      final day = HijriDateService.gregorianOf(1448, 12, 9);
      final list = HijriDateService.upcomingOccasions(day);
      expect(list[0].occasion.name, 'يوم عرفة');
      expect(list[0].daysLeftLabel, 'النهارده');
      expect(list[1].occasion.name, 'عيد الأضحى');
      expect(list[1].daysLeftLabel, 'بكرة');
    });

    test('offset moves occasions by a day', () {
      final now = DateTime(2026, 12, 15);
      final base = HijriDateService.upcomingOccasions(now).first;
      final ahead = HijriDateService.upcomingOccasions(now, offset: 1).first;
      expect(ahead.gregorian, base.gregorian.subtract(const Duration(days: 1)));
      expect(ahead.daysLeft, base.daysLeft - 1);
    });
  });

  test('days left labels', () {
    expect(HijriDateService.daysLeftLabel(0), 'النهارده');
    expect(HijriDateService.daysLeftLabel(1), 'بكرة');
    expect(HijriDateService.daysLeftLabel(2), 'باقي يومين');
    expect(HijriDateService.daysLeftLabel(5), 'باقي ٥ أيام');
    expect(HijriDateService.daysLeftLabel(23), 'باقي ٢٣ يوم');
  });

  test('Gregorian formatting', () {
    expect(HijriDateService.formatGregorian(DateTime(2026, 12, 10)), 'الخميس ١٠ ديسمبر ٢٠٢٦');
  });

  test('month grid for Rajab 1448', () {
    final today = HijriDateService.today(DateTime(2026, 12, 15));
    final m = HijriMonth.build(1448, 7, today: today);
    expect(m.title, 'رجب ١٤٤٨ هـ');
    expect(m.gregorianSpan, 'ديسمبر ٢٠٢٦ · يناير ٢٠٢٧');
    expect(m.days, hasLength(30));
    expect(m.leadingBlanks, 5, reason: '1 Rajab is a Thursday; Saturday-first week');
    expect(m.days.where((d) => d.isToday).single.day, 6);
    expect(m.days.where((d) => d.isWhiteDay).map((d) => d.day), [13, 14, 15]);
    expect(m.days.first.isMondayOrThursday, isTrue);
    expect(m.days[1].isMondayOrThursday, isFalse);
    expect(m.days.last.gregorian, DateTime(2027, 1, 8));

    final ramadan = HijriMonth.build(1448, 9, today: today);
    expect(ramadan.gregorianSpan, 'فبراير · مارس ٢٠٢٧');
    expect(ramadan.days.any((d) => d.isToday), isFalse);
  });
}
