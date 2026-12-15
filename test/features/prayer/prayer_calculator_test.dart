import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/prayer/domain/models/prayer.dart';
import 'package:quran/features/prayer/domain/prayer_calculator.dart';

void main() {
  final cairo = City.all.first.location;
  const egy = CalcSettings();

  test('times come in prayer order on one local day', () {
    final t = PrayerCalculator.day(DateTime(2026, 12, 15), cairo, egy);
    final list = Prayer.values.map((p) => t[p]).toList();
    for (var i = 1; i < list.length; i++) {
      expect(list[i].isAfter(list[i - 1]), isTrue, reason: '${Prayer.values[i]}');
    }
    expect(t[Prayer.fajr].day, 15);
  });

  test('Cairo in mid December is near the published Egyptian times', () {
    // Compared in UTC so the test does not depend on the machine's zone.
    final t = PrayerCalculator.day(DateTime(2026, 12, 15), cairo, egy);
    int m(DateTime d) => d.toUtc().hour * 60 + d.toUtc().minute;
    // Published (approx.): Fajr 05:13, Dhuhr 11:52, Maghrib 16:59 local = UTC+2.
    expect(m(t[Prayer.fajr]), closeTo(3 * 60 + 13, 4));
    expect(m(t[Prayer.dhuhr]), closeTo(9 * 60 + 52, 4));
    expect(m(t[Prayer.maghrib]), closeTo(14 * 60 + 59, 4));
  });

  test('hanafi asr is later', () {
    final a = PrayerCalculator.day(DateTime(2026, 12, 15), cairo, egy)[Prayer.asr];
    final h = PrayerCalculator.day(DateTime(2026, 12, 15), cairo, egy.copyWith(hanafiAsr: true))[Prayer.asr];
    expect(h.difference(a).inMinutes, greaterThan(20));
  });

  test('next prayer skips sunrise and rolls to tomorrow after isha', () {
    final t = PrayerCalculator.day(DateTime(2026, 12, 15), cairo, egy);
    final afterFajr = PrayerCalculator.next(t[Prayer.fajr].add(const Duration(minutes: 1)), cairo, egy);
    expect(afterFajr.prayer, Prayer.dhuhr);
    final late = PrayerCalculator.next(t[Prayer.isha].add(const Duration(minutes: 1)), cairo, egy);
    expect(late.prayer, Prayer.fajr);
    expect(late.at.day, 16);
  });

  test('qibla from Cairo is about 136° and ~1290 km', () {
    expect(PrayerCalculator.qibla(cairo), closeTo(136.1, 1));
    expect(PrayerCalculator.distanceToMakkahKm(cairo), closeTo(1290, 20));
  });

  test('method from time zone and json round trip', () {
    expect(CalcMethod.forTimeZone('Africa/Cairo'), CalcMethod.egyptian);
    expect(CalcMethod.forTimeZone('Asia/Riyadh'), CalcMethod.ummAlQura);
    expect(CalcMethod.forTimeZone('America/Chicago'), CalcMethod.northAmerica);
    expect(CalcMethod.forTimeZone('Asia/Tokyo'), CalcMethod.muslimWorldLeague);
    const s = CalcSettings(method: CalcMethod.kuwait, hanafiAsr: true, hijriOffset: -1);
    expect(CalcSettings.fromJson(s.toJson()), s);
  });

  test('Friday dhuhr is called Jumuah', () {
    expect(Prayer.dhuhr.labelOn(DateTime(2026, 12, 18)), 'الجمعة');
    expect(Prayer.dhuhr.labelOn(DateTime(2026, 12, 17)), 'الظهر');
  });
}
