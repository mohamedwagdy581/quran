import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/data/services/adhan_notification_scheduler.dart';
import 'package:quran/features/prayer/domain/adhan_planner.dart';
import 'package:quran/features/prayer/domain/adhan_sound_picker.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/prayer/domain/models/muezzin.dart';
import 'package:quran/features/prayer/domain/muezzin_sounds.dart';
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

class FakeMuezzins implements MuezzinSounds {
  bool offline = false;
  Completer<void>? gate, _playing;
  final deleted = <String>[];
  @override
  Future<String> download(Muezzin m, {void Function(double p)? onProgress}) async {
    onProgress?.call(.5);
    await gate?.future;
    if (offline) throw Exception('offline');
    return 'content://media/external_primary/audio/media/${m.id}';
  }

  @override
  Future<bool> exists(String sound) async => !deleted.contains(sound);
  @override
  Future<void> delete(String sound) async => deleted.add(sound);
  @override
  Future<void> listen(Muezzin m, AdhanSettings settings) async {
    if (offline) throw Exception('offline');
    await stop();
    await (_playing = Completer<void>()).future;
  }

  @override
  Future<void> stop() async {
    _playing?.complete();
    _playing = null;
  }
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

    test('the bundled muezzin is the default; iOS falls back to a notification', () {
      const a = AdhanSettings();
      expect(a.effectiveMode, AdhanMode.full);
      expect(a.muezzin().name, 'علي بن أحمد ملا');
      expect(a.muezzin(fajr: true), Muezzin.bundled);
      expect(const AdhanSettings(mode: AdhanMode.silent).effectiveMode, AdhanMode.silent);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      expect(a.effectiveMode, AdhanMode.notification);
    });

    test('41 IslamHouse recordings, 3 of them for Fajr', () {
      expect(Muezzin.all, hasLength(41));
      expect(Muezzin.all.map((m) => m.id).toSet(), hasLength(41));
      expect(Muezzin.all.where((m) => m.isFajr).map((m) => m.id), ['020', '039', '040']);
      expect(Muezzin.byId('031')!.url.toString(),
          'https://d1.islamhouse.com/data/ar/ih_sounds/chain/Athan/ar_031_Athan.mp3');
    });

    test('settings json round trip and bad data', () {
      const a = AdhanSettings(active: true, mode: AdhanMode.silent, muezzinId: '031', fajrMuezzinId: '039', downloads: {'031': 'content://x/1'}, preAlertMinutes: 15, perPrayer: {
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
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, FakeSounds(), FakeMuezzins());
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
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, sounds, FakeMuezzins());
      await cubit.load();
      await cubit.setAdhan(cubit.state.adhan.copyWith(active: true));

      await cubit.setMode(AdhanMode.custom); // cancelled
      expect(cubit.state.adhan.mode, AdhanMode.full);
      sounds.bad = true;
      await cubit.setMode(AdhanMode.custom);
      expect(cubit.state.badFile, isTrue);
      expect(cubit.state.adhan.mode, AdhanMode.full);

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

    test('muezzin: download then use, separate Fajr, delete falls back', () async {
      await repo.setLocation(cairo);
      final sounds = FakeMuezzins()..gate = Completer<void>();
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, FakeSounds(), sounds);
      await cubit.load();
      await cubit.setAdhan(cubit.state.adhan.copyWith(active: true));
      final basit = Muezzin.byId('031')!, fajr = Muezzin.byId('039')!;

      final downloading = cubit.selectMuezzin(basit);
      await pumpEventQueue();
      expect(cubit.state.progress, {'031': .5});
      expect(cubit.state.adhan.muezzin(), Muezzin.bundled);
      sounds.gate!.complete();
      await downloading;
      expect(cubit.state.progress, isEmpty);
      expect(repo.adhan.muezzin(), basit);
      expect(repo.adhan.muezzin(fajr: true), basit);

      await cubit.selectMuezzin(fajr, fajr: true);
      expect(repo.adhan.muezzin(fajr: true), fajr);
      expect(repo.adhan.muezzin(), basit);
      expect(scheduler.scheduled.where((a) => a.fajr), isNotEmpty);

      await cubit.selectMuezzin(null, fajr: true);
      expect(repo.adhan.fajrMuezzinId, isNull);
      await cubit.deleteMuezzin(basit);
      expect(repo.adhan.muezzin(), Muezzin.bundled);
      expect(sounds.deleted, ['content://media/external_primary/audio/media/031']);
      await cubit.close();
    });

    test('muezzin: a failed download changes nothing; leaving the page keeps a good one', () async {
      final sounds = FakeMuezzins()..offline = true;
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, FakeSounds(), sounds);
      await cubit.load();
      await cubit.selectMuezzin(Muezzin.byId('034'));
      expect(cubit.state.soundFailed, isTrue);
      expect(repo.adhan.downloads, isEmpty);

      sounds
        ..offline = false
        ..gate = Completer<void>();
      final downloading = cubit.selectMuezzin(Muezzin.byId('034'));
      await cubit.close();
      sounds.gate!.complete();
      await downloading;
      expect(repo.adhan.muezzin().id, '034');
    });

    test('muezzin: listening to another one stops the first', () async {
      final sounds = FakeMuezzins();
      final cubit = PrayerSettingsCubit(repo, scheduler, alerts, FakeSounds(), sounds);
      await cubit.load();
      cubit.toggleListen(Muezzin.byId('031')!).ignore();
      cubit.toggleListen(Muezzin.byId('034')!).ignore();
      await pumpEventQueue();
      expect(cubit.state.listening, '034');
      await cubit.toggleListen(Muezzin.byId('034')!);
      await pumpEventQueue();
      expect(cubit.state.listening, isNull);
      sounds.offline = true;
      await cubit.toggleListen(Muezzin.byId('034')!);
      expect(cubit.state.soundFailed, isTrue);
      await cubit.close();
    });

    test('every alert is grouped, or Android 16 mutes it next to an older one', () {
      const custom = CustomAdhan(sound: 'content://media/external_primary/audio/media/7', name: 'القطامي');
      for (final mode in AdhanMode.values) {
        final s = AdhanSettings(active: true, mode: mode, custom: custom);
        for (final pre in [true, false]) {
          expect(AdhanNotificationScheduler.details(s, preAlert: pre).android!.groupKey, isNotNull, reason: '$mode $pre');
        }
      }
    });

    test('muezzin sound, channel and IslamHouse credit', () {
      const s = AdhanSettings(active: true, muezzinId: '031', fajrMuezzinId: '039', downloads: {
        '031': 'content://media/external_primary/audio/media/70',
        '039': 'content://media/external_primary/audio/media/71',
      });
      final d = AdhanNotificationScheduler.details(s, preAlert: false);
      expect(d.android!.channelId, 'adhan_custom_70');
      expect(d.android!.sound!.sound, s.downloads['031']);
      expect(AdhanNotificationScheduler.details(s, preAlert: false, fajr: true).android!.channelId, 'adhan_custom_71');
      final bundled = AdhanNotificationScheduler.details(const AdhanSettings(), preAlert: false).android!;
      expect((bundled.channelId, bundled.sound!.sound), ('adhan_full_008', 'adhan_008'));
      expect(AdhanNotificationScheduler.credited('القاهرة', s, preAlert: false, fajr: false),
          'القاهرة\nبصوت عبد الباسط عبد الصمد · المصدر: IslamHouse.com');
      expect(AdhanNotificationScheduler.credited('القاهرة', s, preAlert: true, fajr: false), 'القاهرة');
    });
  });
}
