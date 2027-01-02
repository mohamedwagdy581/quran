import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/khatma/data/khatma_repo.dart';
import 'package:quran/features/khatma/domain/khatma_plan.dart';
import 'package:quran/features/khatma/domain/wird_nudge.dart';
import 'package:quran/features/khatma/domain/wird_nudges.dart';
import 'package:quran/features/khatma/view/cubit/khatma_cubit.dart';
import 'package:quran/features/khatma/view/cubit/wird_nudge_cubit.dart';
import 'package:quran/features/seasonal/domain/seasonal_alert.dart';
import 'package:quran/features/seasonal/domain/seasonal_alerts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeOs implements SeasonalScheduler {
  List<SeasonalAlert> pending = [];
  @override
  Future<void> clear({int keep = 0}) async {
    await Future<void>.delayed(Duration.zero);
    pending = [];
  }

  @override
  Future<void> schedule(List<SeasonalAlert> alerts) async {
    await Future<void>.delayed(Duration.zero);
    pending = [...pending, ...alerts];
  }
}

void main() {
  final start = DateTime(2027, 1, 10);
  List<DateTime> nights(KhatmaPlan? plan, DateTime now) =>
      [for (final a in WirdNudges.plan(now: now, plan: plan, hour: 22, minute: 0)) a.at];

  group('planning', () {
    test('a week of evenings while the wird is unread, with the pages to read', () {
      final plan = KhatmaPlan(days: 30, start: start);
      final alerts = WirdNudges.plan(now: DateTime(2027, 1, 10, 9), plan: plan, hour: 22, minute: 0);
      expect(alerts, hasLength(WirdNudges.maxAlerts));
      expect(alerts.first.at, DateTime(2027, 1, 10, 22));
      expect(alerts.first.body, contains('من صفحة ١ إلى ٢٠'));
      expect(alerts.first.route, '/quran/khatma');
    });

    test('no khatma, or a finished one: nothing', () {
      expect(nights(null, start), isEmpty);
      expect(nights(KhatmaPlan(days: 2, start: start, done: const {1, 2}), start), isEmpty);
    });

    test('tonight is skipped once its wird is read', () {
      final plan = KhatmaPlan(days: 30, start: start, done: const {1});
      expect(nights(plan, DateTime(2027, 1, 10, 9)).first, DateTime(2027, 1, 11, 22));
    });

    test('days read ahead are skipped', () {
      final plan = KhatmaPlan(days: 30, start: start, done: const {1, 2, 3});
      expect(nights(plan, DateTime(2027, 1, 10, 9)).first, DateTime(2027, 1, 13, 22));
    });

    test('behind, but something was read today: not tonight', () {
      final plan = KhatmaPlan(days: 30, start: start, done: const {1}, lastRead: DateTime(2027, 1, 13));
      expect(nights(plan, DateTime(2027, 1, 13, 20)).first, DateTime(2027, 1, 14, 22));
    });

    test('the time has passed: from tomorrow', () {
      expect(nights(KhatmaPlan(days: 30, start: start), DateTime(2027, 1, 10, 22)).first, DateTime(2027, 1, 11, 22));
    });

    test('an overdue khatma still nudges until it is finished', () {
      final plan = KhatmaPlan(days: 15, start: start, done: {for (var d = 1; d < 15; d++) d});
      expect(nights(plan, DateTime(2027, 2, 10, 9)), hasLength(WirdNudges.maxAlerts));
    });
  });

  // Needs a zone with summer time, such as TZ=Africa/Cairo.
  test('the day number does not slip when summer time starts', () {
    final plan = KhatmaPlan(days: 60, start: DateTime(2027, 4, 20));
    expect(plan.dayOf(DateTime(2027, 5, 5, 9)), 16);
  });

  group('saved', () {
    late KhatmaRepo repo;
    late FakeOs os;
    var now = DateTime(2027, 1, 10, 9);
    late WirdNudges nudges;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repo = KhatmaRepo(await PrefsStorage.create());
      os = FakeOs();
      now = DateTime(2027, 1, 10, 9);
      nudges = WirdNudges(repo, os, now: () => now);
    });

    test('off at first; on after the OS allows it', () async {
      var allowed = false, replanned = 0;
      await repo.save(KhatmaPlan(days: 30, start: start));
      await nudges.refresh();
      expect(os.pending, isEmpty);
      expect(nudges.reserved, 0);
      final cubit = WirdNudgeCubit(repo, nudges, requestPermission: () async => allowed, makeRoom: () async => replanned++);
      await cubit.setEnabled(true);
      expect(cubit.state.permissionDenied, isTrue);
      final again = expectLater(cubit.stream, emitsThrough(cubit.state));
      await cubit.setEnabled(true);
      await again; // refused again: the page says so again
      expect(cubit.state.nudge.enabled, isFalse);
      allowed = true;
      await cubit.setEnabled(true);
      expect(os.pending, hasLength(WirdNudges.maxAlerts));
      expect(nudges.reserved, WirdNudges.maxAlerts);
      expect(replanned, 1);
      await cubit.setTime(20, 30);
      expect(os.pending.first.at, DateTime(2027, 1, 10, 20, 30));
      await cubit.setEnabled(false);
      expect(os.pending, isEmpty);
    });

    test('ticking, unticking and resetting the khatma replan', () async {
      await repo.saveNudge(const WirdNudge(enabled: true));
      final cubit = KhatmaCubit(repo, now: () => now, onChanged: nudges.refresh)..load();
      await cubit.start(30);
      expect(os.pending.first.at.day, 10);
      await cubit.toggleDay(1);
      expect(os.pending.first.at.day, 11);
      await cubit.toggleDay(1);
      expect(os.pending.first.at.day, 10, reason: 'ticked by mistake');
      await cubit.reset();
      expect(os.pending, isEmpty);
    });

    test('catching up on an old day counts as today\'s reading', () async {
      await repo.saveNudge(const WirdNudge(enabled: true));
      await repo.save(KhatmaPlan(days: 30, start: start));
      now = DateTime(2027, 1, 15, 9);
      final cubit = KhatmaCubit(repo, now: () => now, onChanged: nudges.refresh)..load();
      await cubit.toggleDay(1);
      expect(os.pending.first.at.day, 16);
      expect(KhatmaPlan.fromJson(cubit.state.plan!.toJson()), cubit.state.plan);
    });

    test('refreshes at once do not double the alerts', () async {
      await repo.saveNudge(const WirdNudge(enabled: true));
      await repo.save(KhatmaPlan(days: 30, start: start));
      await Future.wait([nudges.refresh(), nudges.refresh()]);
      expect(os.pending, hasLength(WirdNudges.maxAlerts));
    });
  });
}
