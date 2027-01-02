import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/domain/adhan_planner.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/prayer/domain/prayer_alerts.dart';
import 'package:quran/features/prayer/domain/repos/prayer_repo.dart';
import 'package:quran/features/seasonal/data/seasonal_repo.dart';
import 'package:quran/features/seasonal/domain/fasting_planner.dart';
import 'package:quran/features/seasonal/domain/ramadan_planner.dart';
import 'package:quran/features/seasonal/domain/seasonal_alert.dart';
import 'package:quran/features/seasonal/domain/seasonal_alerts.dart';
import 'package:quran/features/seasonal/domain/seasonal_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Both schedulers over one pretend OS, so order and totals can be checked.
class FakeOs implements SeasonalScheduler, AdhanScheduler {
  final log = <String>[];
  List<SeasonalAlert> seasonal = [];
  List<PrayerAlert> adhan = [];
  int peak = 0;
  bool adhanFails = false;
  void _count() => peak = seasonal.length + adhan.length > peak ? seasonal.length + adhan.length : peak;

  @override
  Future<void> clear({int keep = 0}) async {
    log.add('clear');
    await Future<void>.delayed(Duration.zero);
    seasonal = [];
  }

  @override
  Future<void> schedule(List<SeasonalAlert> alerts) async {
    log.add('schedule');
    await Future<void>.delayed(Duration.zero);
    seasonal = [...seasonal, ...alerts];
    _count();
  }

  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async {
    log.add('adhan');
    if (adhanFails) throw StateError('no alarms');
    await Future<void>.delayed(Duration.zero);
    adhan = alerts;
    _count();
  }

  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<bool> canScheduleExact() async => true;
  @override
  Future<void> requestExact() async {}
  @override
  Future<void> preview(AdhanSettings settings) async {}
}

void main() {
  late PrefsStorage storage;
  late PrayerRepo prayer;
  late SeasonalRepo repo;
  late FakeOs os;
  var now = DateTime(2027, 2, 10, 12);

  final all = SeasonalSettings(
    fasting: FastingKind.values.toSet(),
    ramadan: const RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15, taraweehAfter: 10, lastTen: true),
  );

  PrayerAlerts alerts({required bool isIOS, int reserved = 0}) => PrayerAlerts(prayer, os,
      seasonal: SeasonalAlerts(repo, prayer, os, isIOS: isIOS, now: () => now),
      reserved: () => reserved,
      now: () => now);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    prayer = PrayerRepoImpl(storage, timeZone: () => 'Africa/Cairo');
    repo = SeasonalRepo(storage);
    os = FakeOs();
    now = DateTime(2027, 2, 10, 12);
    final c = City.all.firstWhere((c) => c.name == 'القاهرة');
    await prayer.setLocation(PrayerLocation(name: c.name, lat: c.lat, lng: c.lng));
    await prayer.setAdhan(const AdhanSettings(active: true, preAlertMinutes: 10));
    await repo.save(all);
  });

  test('iPhone: the adhan and seasonal reminders share the limit', () async {
    await alerts(isIOS: true).refresh();
    expect(os.seasonal, hasLength(14));
    expect(os.adhan, hasLength(46));
    // The soonest ones are kept.
    expect(os.seasonal.last.at.isBefore(DateTime(2027, 2, 16)), isTrue);
  });

  test('iPhone: with the adhan off, seasonal reminders use its room', () async {
    await prayer.setAdhan(const AdhanSettings());
    await alerts(isIOS: true).refresh();
    expect(os.seasonal, hasLength(56));
  });

  test('iPhone: with no seasonal reminders the adhan keeps its 56', () async {
    await repo.save(const SeasonalSettings());
    await alerts(isIOS: true).refresh();
    expect(os.adhan, hasLength(AdhanPlanner.maxAlerts));
  });

  test('iPhone: room is left for the wird nudges', () async {
    await alerts(isIOS: true, reserved: 7).refresh();
    expect(os.seasonal.length + os.adhan.length, 53);
    await prayer.setAdhan(const AdhanSettings());
    await alerts(isIOS: true, reserved: 7).refresh();
    expect(os.seasonal.length + os.adhan.length, lessThanOrEqualTo(53));
  });

  test('Android: no sharing', () async {
    await alerts(isIOS: false).refresh();
    expect(os.seasonal, hasLength(60));
    expect(os.adhan, hasLength(AdhanPlanner.maxAlerts));
  });

  test('never above the limit while replacing', () async {
    final a = alerts(isIOS: true);
    await repo.save(const SeasonalSettings());
    await a.refresh();
    await repo.save(all);
    await a.refresh();
    await repo.save(const SeasonalSettings());
    await a.refresh();
    expect(os.log.take(3), ['clear', 'adhan', 'schedule']);
    expect(os.peak, lessThanOrEqualTo(60));
  });

  test('two refreshes at once run one after the other; the last settings win', () async {
    final a = alerts(isIOS: true);
    final first = a.refresh();
    await repo.save(const SeasonalSettings(fasting: {FastingKind.whiteDays}));
    await Future.wait([first, a.refresh()]);
    expect(os.log, ['clear', 'adhan', 'schedule', 'clear', 'adhan', 'schedule']);
    expect(os.seasonal, SeasonalAlerts(repo, prayer, os, isIOS: true, now: () => now).plan());
  });

  test('coming back tops up only on a new day', () async {
    final a = alerts(isIOS: true);
    await a.refresh();
    await a.refreshIfNewDay();
    expect(os.log, hasLength(3));
    now = now.add(const Duration(days: 1));
    await a.refreshIfNewDay();
    expect(os.log, hasLength(6));
  });

  test('the moon offset moves Ramadan and fasting reminders', () async {
    now = DateTime(2027, 2, 1);
    final s = SeasonalAlerts(repo, prayer, os, isIOS: false, now: () => now);
    DateTime firstSuhoor() => s.plan().firstWhere((a) => a.title.contains('السحور')).at;
    expect(firstSuhoor().day, 8);
    await prayer.setCalc(prayer.calc.copyWith(hijriOffset: 1));
    expect(firstSuhoor().day, 7);
  });

  test('changed in the middle of Ramadan, the offset moves what is left', () async {
    now = DateTime(2027, 3, 1);
    await prayer.setCalc(prayer.calc.copyWith(hijriOffset: -1));
    await alerts(isIOS: false).refresh();
    List<DateTime> days(String title) => [for (final a in os.seasonal) if (a.title.contains(title)) a.at];
    expect(days('السحور').last.day, 9);
    expect(days('التراويح').last.day, 8);
    expect(days('ستة من شوال').first.day, 11);
  });

  test('a failing adhan does not take the seasonal reminders down', () async {
    os.adhanFails = true;
    await expectLater(alerts(isIOS: true).refresh(), throwsStateError);
    expect(os.seasonal, hasLength(14));
  });

  test('no location: fasting still works, Ramadan is quiet', () async {
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    prayer = PrayerRepoImpl(storage, timeZone: () => 'Africa/Cairo');
    repo = SeasonalRepo(storage);
    await repo.save(all);
    now = DateTime(2027, 1, 10);
    await alerts(isIOS: true).refresh();
    expect(os.seasonal, isNotEmpty);
    expect(os.seasonal.any((a) => a.title.contains('السحور')), isFalse);
  });

  group('settings', () {
    Future<SeasonalSettings> loadWith(Object? old) async {
      SharedPreferences.setMockInitialValues({});
      final st = await PrefsStorage.create();
      if (old != null) await st.setJson('reminders.fasting', old);
      return SeasonalRepo(st).load();
    }

    test('the old Monday and Thursday choice carries over', () async {
      final s = await loadWith({'on': true, 'h': 20, 'm': 30});
      expect(s, const SeasonalSettings(fasting: {FastingKind.mondayThursday}, hour: 20, minute: 30));
      expect((await loadWith({'on': false, 'h': 20, 'm': 30})).fasting, isEmpty);
      final none = await loadWith(null);
      expect(none, const SeasonalSettings());
      expect((none.hour, none.minute), (21, 0));
    });

    test('once saved, the old choice is not read again', () async {
      await storage.setJson('reminders.fasting', {'on': true, 'h': 20, 'm': 30});
      await repo.save(const SeasonalSettings());
      expect(repo.load(), const SeasonalSettings());
      await repo.save(all);
      expect(repo.load(), all);
    });
  });
}
