import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/hijri/domain/hijri_date_service.dart';
import 'package:quran/features/seasonal/domain/fasting_planner.dart';
import 'package:quran/features/seasonal/domain/seasonal_alert.dart';

void main() {
  List<SeasonalAlert> plan(DateTime now, Set<FastingKind> kinds, {int days = 60, int offset = 0}) =>
      FastingPlanner.plan(now: now, kinds: kinds, hour: 21, minute: 0, offset: offset, days: days);
  List<DateTime> evenings(List<SeasonalAlert> a) => [for (final x in a) x.at];
  DateTime at(int y, int m, int d) => DateTime(y, m, d, 21);

  test('white days: the evenings before 13, 14 and 15', () {
    final a = plan(DateTime(2027, 1, 10), {FastingKind.whiteDays}, days: 14);
    expect(evenings(a), [at(2027, 1, 20), at(2027, 1, 21), at(2027, 1, 22)]);
  });

  test('two reasons on one day give one alert naming both', () {
    final a = plan(DateTime(2027, 1, 19), {FastingKind.whiteDays, FastingKind.mondayThursday}, days: 3);
    final wed = a.where((x) => x.at == at(2027, 1, 20)).toList();
    expect(wed, hasLength(1));
    expect(wed.single.body, allOf(contains('الخميس'), contains('الأيام البيض')));
  });

  test('Monday and Thursday stop for Ramadan and Eid', () {
    final a = evenings(plan(DateTime(2027, 2, 1), {FastingKind.mondayThursday}, days: 45));
    expect(a.first, at(2027, 2, 3));
    expect(a[1], at(2027, 3, 10));
    // Thursday 2 Shawwal 1450 may still be Eid somewhere.
    expect(FastingPlanner.isExcluded(const HijriDate(year: 1450, month: 10, day: 2)), isTrue);
  });

  test('no fast on the days of tashreeq', () {
    final monday = evenings(plan(DateTime(2027, 5, 10), {FastingKind.mondayThursday}, days: 12));
    expect(monday, isNot(contains(at(2027, 5, 16))));
    expect(monday, contains(at(2027, 5, 19)));
    final white = evenings(plan(DateTime(2027, 5, 10), {FastingKind.whiteDays}, days: 14));
    expect(white, [at(2027, 5, 19), at(2027, 5, 20)]);
  });

  test("Arafah, Tasu'a and Ashura", () {
    final a = evenings(plan(DateTime(2027, 5, 10), {FastingKind.ashuraArafah}));
    expect(a, [at(2027, 5, 14), at(2027, 6, 13), at(2027, 6, 14)]);
  });

  test('six of Shawwal: a start and a later nudge', () {
    final a = plan(DateTime(2027, 3, 1), {FastingKind.shawwal});
    // Not on the evening of 1 Shawwal: a country that completed 30 days has Eid the next day.
    expect(evenings(a), [at(2027, 3, 10), at(2027, 3, 27)]);
    expect(a.first.title, 'ستة من شوال');
  });

  test('the late Shawwal nudge survives a shared day', () {
    // 20 Shawwal 1450 is a Monday.
    final a = plan(DateTime(2029, 2, 20), {FastingKind.shawwal, FastingKind.mondayThursday});
    final both = a.where((x) => x.body.contains('ستة') && x.body.contains('الاثنين')).toList();
    expect(both, hasLength(1));
    expect(both.single.body, contains('قارب الشهر على الانتهاء'));
  });

  test('a time after midnight belongs to the fasting day itself', () {
    final a = FastingPlanner.plan(
        now: DateTime(2027, 5, 10), kinds: {FastingKind.ashuraArafah}, hour: 0, minute: 30, days: 10);
    expect(a.single.at, DateTime(2027, 5, 15, 0, 30));
    expect(a.single.title, isNot(contains('غدًا')));
  });

  test('moon offset moves Hijri days, not weekdays', () {
    final now = DateTime(2027, 1, 10);
    expect(evenings(plan(now, {FastingKind.whiteDays}, days: 14, offset: 1)).first, at(2027, 1, 19));
    expect(evenings(plan(now, {FastingKind.mondayThursday}, days: 14, offset: 1)),
        evenings(plan(now, {FastingKind.mondayThursday}, days: 14)));
  });

  test('an evening that has passed is skipped; no kinds, no alerts', () {
    expect(plan(DateTime(2027, 1, 20, 21, 1), {FastingKind.whiteDays}, days: 5).first.at, at(2027, 1, 21));
    expect(plan(DateTime(2027, 1, 20), const {}), isEmpty);
  });

  test('every excluded day', () {
    bool ex(int m, int d) => FastingPlanner.isExcluded(HijriDate(year: 1448, month: m, day: d));
    expect([ex(9, 1), ex(9, 29), ex(10, 1), ex(12, 10), ex(12, 13)], everyElement(isTrue));
    expect([ex(8, 29), ex(10, 3), ex(12, 9), ex(12, 14)], everyElement(isFalse));
  });
}
