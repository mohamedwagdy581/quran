import 'dart:math' as math;

import '../../prayer/domain/adhan_planner.dart';
import '../../prayer/domain/repos/prayer_repo.dart';
import '../data/seasonal_repo.dart';
import 'fasting_planner.dart';
import 'ramadan_planner.dart';
import 'seasonal_alert.dart';

/// Puts seasonal reminders into the OS.
abstract interface class SeasonalScheduler {
  /// Removes the reminders, but for the first [keep]: those that [schedule]
  /// is about to replace, so closing the app in between loses none.
  Future<void> clear({int keep = 0});
  Future<void> schedule(List<SeasonalAlert> alerts);
}

/// Plans fasting and Ramadan reminders within what the OS allows.
class SeasonalAlerts {
  SeasonalAlerts(this._repo, this._prayer, this._scheduler, {required this.isIOS, DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final SeasonalRepo _repo;
  final PrayerRepo _prayer;
  final SeasonalScheduler _scheduler;
  final DateTime Function() _now;

  /// iOS keeps only the 64 soonest pending notifications of an app.
  final bool isIOS;

  /// The 64 minus the four daily/weekly reminders.
  static const _iosShared = 60;
  static const _iosBesideAdhan = 14;
  static const _android = 60;

  /// Soonest first, cut to the room there is beside [reserved] other alerts.
  List<SeasonalAlert> plan({int reserved = 0}) {
    final s = _repo.load();
    final now = _now();
    final all = [
      ...FastingPlanner.plan(
        now: now,
        kinds: s.fasting,
        hour: s.hour,
        minute: s.minute,
        offset: _prayer.calc.hijriOffset,
      ),
      ...RamadanPlanner.plan(now: now, settings: s.ramadan, location: _prayer.location, calc: _prayer.calc),
    ]..sort((a, b) => a.at.compareTo(b.at));
    final max = !isIOS
        ? _android
        : _prayer.adhan.active
            ? _iosBesideAdhan
            : AdhanPlanner.maxAlerts - reserved;
    return all.take(max).toList();
  }

  /// How many adhan alerts fit beside [others].
  int adhanRoom(int others) =>
      isIOS ? math.min(AdhanPlanner.maxAlerts, _iosShared - others) : AdhanPlanner.maxAlerts;

  Future<void> clear({int keep = 0}) => _scheduler.clear(keep: keep);
  Future<void> schedule(List<SeasonalAlert> alerts) => _scheduler.schedule(alerts);
}
