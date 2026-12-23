import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/data/services/adhan_notification_scheduler.dart';
import 'package:quran/features/prayer/domain/adhan_planner.dart';
import 'package:quran/features/prayer/domain/adhan_sound_picker.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/prayer/domain/models/prayer.dart';
import 'package:quran/features/prayer/domain/prayer_alerts.dart';
import 'package:quran/features/prayer/domain/repos/prayer_repo.dart';
import 'package:quran/features/prayer/view/cubit/location_cubit.dart';
import 'package:quran/features/prayer/view/cubit/prayer_home_cubit.dart';
import 'package:quran/features/prayer/view/cubit/prayer_settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements AdhanScheduler {
  bool allow = true, exact = false;
  List<PrayerAlert> scheduled = [];
  @override
  Future<bool> requestPermission() async => allow;
  @override
  Future<bool> canScheduleExact() async => exact;
  @override
  Future<void> requestExact() async => exact = true;
  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async => scheduled = alerts;
  AdhanSettings? previewed;
  @override
  Future<void> preview(AdhanSettings settings) async => previewed = settings;
}

class FakeSounds implements AdhanSoundPicker {
  CustomAdhan? next;
  bool bad = false;
  final deleted = <CustomAdhan>[];
  @override
  Future<bool> isSupported() async => true;
  @override
  Future<CustomAdhan?> pick() async => bad ? throw Exception('bad file') : next;
  @override
  Future<bool> exists(CustomAdhan sound) async => !deleted.contains(sound);
  @override
  Future<void> delete(CustomAdhan sound) async => deleted.add(sound);
}

class FakeGps implements LocationService {
  ({double lat, double lng})? pos;
  LocationProblem? problem;
  @override
  Future<({double lat, double lng})> current() async {
    if (problem != null) throw LocationException(problem!);
    return pos!;
  }

  @override
  Future<void> openSettings() async {}
}

void main() {
  final cairo = City.all.first.location;
  final now = DateTime(2026, 12, 15, 9, 0);

  group('planner', () {
    test('nothing when inactive', () {
      expect(AdhanPlanner.plan(now: now, location: cairo, calc: const CalcSettings(), adhan: const AdhanSettings()), isEmpty);
    });

    test('future alerts only, in order, unique ids, capped for iOS', () {
      final alerts = AdhanPlanner.plan(
        now: now,
        location: cairo,
        calc: const CalcSettings(),
        adhan: const AdhanSettings(active: true, preAlertMinutes: 10),
      );
      expect(alerts, hasLength(AdhanPlanner.maxAlerts));
      expect(alerts.first.at.isAfter(now), isTrue);
      expect(alerts.first.preAlert, isTrue, reason: 'dhuhr heads-up comes first at 9:00');
      expect(alerts.first.title, contains('١٠'));
      expect(alerts.map((a) => a.id).toSet(), hasLength(alerts.length));
      for (var i = 1; i < alerts.length; i++) {
        expect(alerts[i].at.isAfter(alerts[i - 1].at), isTrue);
      }
      expect(alerts.any((a) => a.title.contains('الشروق')), isFalse);
    });

    test('per-prayer switch and Friday naming', () {
      final alerts = AdhanPlanner.plan(
        now: now,
        location: cairo,
        calc: const CalcSettings(),
        adhan: const AdhanSettings(active: true, perPrayer: {
          Prayer.fajr: false,
          Prayer.dhuhr: true,
          Prayer.asr: false,
          Prayer.maghrib: false,
          Prayer.isha: false,
        }),
        days: 7,
      );
      expect(alerts, hasLength(7));
      expect(alerts.where((a) => a.title.contains('الجمعة')), hasLength(1)); // Fri 18 Dec
    });

    test('audio modes fall back to a notification while no muezzin is bundled', () {
      expect(const AdhanSettings(mode: AdhanMode.full).effectiveMode, AdhanMode.notification);
      expect(const AdhanSettings(mode: AdhanMode.silent).effectiveMode, AdhanMode.silent);
    });

    test('settings json round trip and bad data', () {
      const a = AdhanSettings(active: true, mode: AdhanMode.silent, preAlertMinutes: 15, perPrayer: {
        Prayer.fajr: false, Prayer.dhuhr: true, Prayer.asr: true, Prayer.maghrib: true, Prayer.isha: true,
      });
      expect(AdhanSettings.fromJson(a.toJson()), a);
      expect(AdhanSettings.fromJson({'pre': 7, 'mode': 'x'}).preAlertMinutes, 0);
    });
  });

  group('cubits', () {
    late PrayerRepo repo;
    late FakeScheduler scheduler;
    late PrayerAlerts alerts;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repo = PrayerRepoImpl(await PrefsStorage.create(), timeZone: () => 'Asia/Riyadh');
      scheduler = FakeScheduler();
      alerts = PrayerAlerts(repo, scheduler, now: () => now);
    });

    test('default method follows the time zone', () {
      expect(repo.calc.method, CalcMethod.ummAlQura);
    });

    test('home: no location, then times and next prayer', () async {
      final cubit = PrayerHomeCubit(repo, alerts, now: () => now)..load();
      expect(cubit.state.location, isNull);
      await repo.setLocation(cairo);
      cubit.load();
      expect(cubit.state.next!.prayer, Prayer.dhuhr);
      expect(cubit.state.left.inHours, inInclusiveRange(2, 3));
      await cubit.close();
    });

    test('home: activate needs permission, then schedules', () async {
      await repo.setLocation(cairo);
      final cubit = PrayerHomeCubit(repo, alerts, now: () => now)..load();
      expect(await cubit.activate(() async => false), isFalse);
      expect(scheduler.scheduled, isEmpty);
      expect(await cubit.activate(() async => true), isTrue);
      expect(repo.adhan.active, isTrue);
      expect(scheduler.scheduled, isNotEmpty);
      final before = scheduler.scheduled.length;
      await cubit.toggleBell(Prayer.fajr);
      expect(scheduler.scheduled.length, lessThan(before));
      await cubit.close();
    });

    test('home: warns when alarms are not exact, then asks', () async {
      await repo.setLocation(cairo);
      final cubit = PrayerHomeCubit(repo, alerts, scheduler: scheduler, now: () => now)..load();
      await cubit.activate(() async => true);
      expect(cubit.state.exact, isFalse);
      await cubit.allowExact();
      expect(cubit.state.exact, isTrue);
      await cubit.close();
    });

    test('location: picking a city sets its method; GPS names the nearby city', () async {
      final gps = FakeGps()..pos = (lat: 30.06, lng: 31.25);
      final cubit = LocationCubit(repo, gps, alerts);
      await cubit.pick(City.all.firstWhere((c) => c.name == 'دبي'));
      expect(repo.location!.name, 'دبي');
      expect(repo.calc.method, CalcMethod.dubai);

      await LocationCubit(repo, gps, alerts).useGps();
      expect(repo.location!.name, 'القاهرة');
      expect(repo.location!.fromGps, isTrue);
      expect(repo.calc.method, CalcMethod.egyptian);

      gps.pos = (lat: 64.1, lng: -21.9); // Reykjavik: no city nearby
      await LocationCubit(repo, gps, alerts).useGps();
      expect(repo.location!.name, 'موقعك الحالي');
    });

    test('location: GPS problem is reported and nothing saved', () async {
      final gps = FakeGps()..problem = LocationProblem.deniedForever;
      final cubit = LocationCubit(repo, gps, alerts);
      await cubit.useGps();
      expect(cubit.state.problem, LocationProblem.deniedForever);
      expect(repo.location, isNull);
    });

    test('settings: enabling asks permission; changes reschedule', () async {
      await repo.setLocation(cairo);
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, FakeSounds());
      await cubit.load();
      expect(cubit.state.exact, isFalse);
      scheduler.allow = false;
      await cubit.setAdhan(cubit.state.adhan.copyWith(active: true));
      expect(cubit.state.permissionDenied, isTrue);
      expect(repo.adhan.active, isFalse);
      scheduler.allow = true;
      await cubit.setAdhan(cubit.state.adhan.copyWith(active: true));
      expect(scheduler.scheduled, isNotEmpty);
      await cubit.setCalc(cubit.state.calc.copyWith(hijriOffset: 1));
      expect(repo.calc.hijriOffset, 1);
      await cubit.allowExact();
      expect(cubit.state.exact, isTrue);
    });

    test('own adhan file: cancel, bad file, pick, replace', () async {
      const first = CustomAdhan(sound: 'content://media/external_primary/audio/media/7', name: 'القطامي');
      const second = CustomAdhan(sound: 'content://media/external_primary/audio/media/9', name: 'الحصري');
      final sounds = FakeSounds();
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, sounds);
      await cubit.load();
      await cubit.setAdhan(cubit.state.adhan.copyWith(active: true));

      await cubit.setMode(AdhanMode.custom); // cancelled
      expect(cubit.state.adhan.mode, AdhanMode.notification);
      sounds.bad = true;
      await cubit.setMode(AdhanMode.custom);
      expect(cubit.state.badFile, isTrue);
      expect(cubit.state.adhan.mode, AdhanMode.notification);

      sounds
        ..bad = false
        ..next = first;
      await cubit.setMode(AdhanMode.custom);
      expect(cubit.state.badFile, isFalse);
      expect(repo.adhan.mode, AdhanMode.custom);
      expect(repo.adhan.custom, first);

      sounds.next = second;
      await cubit.setMode(AdhanMode.silent);
      await cubit.setMode(AdhanMode.custom); // remembered, no picker
      expect(repo.adhan.custom, first);
      await cubit.pickCustom();
      expect(repo.adhan.custom, second);
      expect(sounds.deleted, [first]);

      await cubit.preview();
      expect(scheduler.previewed?.custom, second);
    });

    test('own adhan file sets the sound and its own channel', () {
      const custom = CustomAdhan(sound: 'content://media/external_primary/audio/media/7', name: 'القطامي');
      const s = AdhanSettings(active: true, mode: AdhanMode.custom, custom: custom);
      final d = AdhanNotificationScheduler.details(s, preAlert: false);
      expect(d.android!.channelId, 'adhan_custom_7');
      expect(d.android!.sound!.sound, custom.sound);
      expect(d.iOS!.sound, custom.sound);
      expect(const AdhanSettings(mode: AdhanMode.custom).effectiveMode, AdhanMode.notification);
    });
  });
}
