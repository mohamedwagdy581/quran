import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/prayer/domain/models/prayer.dart';
import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/prayer/domain/prayer_calculator.dart';
import 'package:quran/features/seasonal/domain/ramadan_planner.dart';
import 'package:quran/features/seasonal/domain/seasonal_alert.dart';

void main() {
  final city = City.all.firstWhere((c) => c.name == 'القاهرة');
  final cairo = PrayerLocation(name: city.name, lat: city.lat, lng: city.lng);
  final before = DateTime(2027, 2, 1);

  List<SeasonalAlert> plan(RamadanAlertSettings s, {DateTime? now, int offset = 0, bool noPlace = false}) =>
      RamadanPlanner.plan(
        now: now ?? before,
        settings: s,
        location: noPlace ? null : cairo,
        calc: CalcSettings(hijriOffset: offset),
      );
  DateTime time(DateTime day, Prayer p) => PrayerCalculator.day(day, cairo, const CalcSettings())[p];

  test('suhoor: every day of Ramadan, the chosen time before fajr', () {
    final a = plan(const RamadanAlertSettings(suhoorBefore: 60));
    expect(a, hasLength(29));
    for (var i = 0; i < 29; i++) {
      final day = DateTime(2027, 2, 8 + i);
      expect(a[i].at, time(day, Prayer.fajr).subtract(const Duration(minutes: 60)));
    }
  });

  test('iftar: before maghrib', () {
    final a = plan(const RamadanAlertSettings(iftarBefore: 15));
    expect(a, hasLength(29));
    expect(a.first.at, time(DateTime(2027, 2, 8), Prayer.maghrib).subtract(const Duration(minutes: 15)));
  });

  test('taraweeh: from the night before the 1st to the night before the last day', () {
    final a = plan(const RamadanAlertSettings(taraweehAfter: 10));
    expect(a, hasLength(29));
    expect(a.first.at, time(DateTime(2027, 2, 7), Prayer.isha).add(const Duration(minutes: 10)));
    expect(a.last.at, time(DateTime(2027, 3, 7), Prayer.isha).add(const Duration(minutes: 10)));
  });

  test('odd nights of the last ten', () {
    final a = plan(const RamadanAlertSettings(lastTen: true));
    expect([for (final x in a) (x.at.month, x.at.day)], [(2, 27), (3, 1), (3, 3), (3, 5), (3, 7)]);
    expect(a.first.at, time(DateTime(2027, 2, 27), Prayer.isha).add(const Duration(hours: 1)));
  });

  test('moon offset moves the whole month', () {
    final a = plan(const RamadanAlertSettings(suhoorBefore: 60), offset: 1);
    expect((a.first.at.month, a.first.at.day), (2, 7));
  });

  test('only future alerts, soonest first', () {
    const all = RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15, taraweehAfter: 10, lastTen: true);
    final now = DateTime(2027, 2, 20, 12);
    final a = plan(all, now: now);
    expect(a.every((x) => x.at.isAfter(now)), isTrue);
    expect([for (final x in a) x.at], [...a.map((x) => x.at)]..sort());
    final after = plan(all, now: DateTime(2027, 3, 20));
    expect(after.first.at.year, 2028);
  });

  test('no location or nothing on: no alerts', () {
    expect(plan(const RamadanAlertSettings(suhoorBefore: 60), noPlace: true), isEmpty);
    expect(plan(const RamadanAlertSettings()), isEmpty);
  });

  test('settings json round trip and bad data', () {
    const s = RamadanAlertSettings(suhoorBefore: 45, taraweehAfter: 0, lastTen: true);
    expect(RamadanAlertSettings.fromJson(s.toJson()), s);
    expect(RamadanAlertSettings.fromJson({'suhoor': 7, 'iftar': 'x', 'last': 1}), const RamadanAlertSettings());
    expect(RamadanAlertSettings.fromJson(null), const RamadanAlertSettings());
  });
}
