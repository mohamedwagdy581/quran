import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/khatma/data/khatma_repo.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/ramadan/view/cubit/ramadan_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ramadan 1448 assumed to start 2027-02-08, 30 days.
class FakeCalendar implements RamadanCalendar {
  FakeCalendar(this.h);
  ({int year, int month, int day}) h;
  @override
  ({int year, int month, int day}) today(DateTime now) => h;
  @override
  DateTime ramadanStart(int hYear) => DateTime(2027, 2, 8);
  @override
  int ramadanLength(int hYear) => 30;
}

void main() {
  late PrayerRepoImpl prayer;
  late KhatmaRepo khatma;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await PrefsStorage.create();
    prayer = PrayerRepoImpl(storage, timeZone: () => 'Africa/Cairo');
    khatma = KhatmaRepo(storage);
    await prayer.setLocation(City.all.first.location);
  });

  test('before Ramadan: days to go and a 30-day imsakiya', () {
    final cubit = RamadanCubit(prayer, FakeCalendar((year: 1448, month: 7, day: 5)), khatma,
        now: () => DateTime(2026, 12, 15, 12))
      ..load();
    final s = cubit.state;
    expect(s.inRamadan, isFalse);
    expect(s.daysToGo, 55);
    expect(s.days, hasLength(30));
    final d = s.days.first;
    expect(d.fajr.difference(d.imsak), const Duration(minutes: 10));
    expect(d.maghrib.isAfter(d.fajr), isTrue);
  });

  test('in Ramadan: today row and next event flips from iftar to imsak', () {
    var now = DateTime(2027, 2, 10, 14);
    final cubit = RamadanCubit(prayer, FakeCalendar((year: 1448, month: 9, day: 3)), khatma, now: () => now)..load();
    expect(cubit.state.todayIndex, 2);
    expect(cubit.state.nextEvent!.label, 'الإفطار');
    now = DateTime(2027, 2, 10, 22);
    cubit.load();
    expect(cubit.state.nextEvent!.label, contains('الإمساك'));
    expect(cubit.state.nextEvent!.at.day, 11);
  });

  test('after Ramadan the next year is shown', () {
    final cubit = RamadanCubit(prayer, FakeCalendar((year: 1448, month: 10, day: 2)), khatma,
        now: () => DateTime(2027, 3, 11))
      ..load();
    expect(cubit.state.hYear, 1449);
  });

  test('Ramadan khatma covers the days left', () async {
    final cubit = RamadanCubit(prayer, FakeCalendar((year: 1448, month: 9, day: 11)), khatma,
        now: () => DateTime(2027, 2, 18, 10))
      ..load();
    await cubit.startKhatma();
    expect(khatma.load()!.days, 20);
    expect(cubit.state.hasKhatma, isTrue);
  });
}
