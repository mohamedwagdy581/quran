import '../../seasonal/domain/seasonal_alerts.dart';
import 'adhan_planner.dart';
import 'repos/prayer_repo.dart';

/// Keeps the OS's dated alerts (adhan, and the seasonal reminders that share
/// its limit) in line with the saved settings.
/// Call [refresh] on app start and after any prayer or seasonal setting changes.
class PrayerAlerts {
  PrayerAlerts(this._repo, this._scheduler, {this._seasonal, int Function()? reserved, DateTime Function()? now})
      : _reserved = reserved ?? (() => 0),
        _now = now ?? DateTime.now;

  final PrayerRepo _repo;
  final AdhanScheduler _scheduler;
  final SeasonalAlerts? _seasonal;
  /// Dated alerts planned elsewhere, which need room on iOS too.
  final int Function() _reserved;
  final DateTime Function() _now;

  Future<void> _last = Future.value();
  DateTime? _day;

  /// Refreshes run one at a time, so two of them never mix their alerts.
  Future<void> refresh() => _last = _last.catchError((_) {}).then((_) => _run());

  /// Alerts are planned some days ahead: top them up when the app comes back
  /// on a later day without having been restarted.
  Future<void> refreshIfNewDay() async {
    if (_day != _today()) await refresh();
  }

  DateTime _today() {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  Future<void> _run() async {
    final day = _today();
    final loc = _repo.location;
    final adhan = _repo.adhan;
    final reserved = _reserved();
    final seasonal = _seasonal?.plan(reserved: reserved) ?? const [];
    final alerts = loc == null
        ? const <PrayerAlert>[]
        : AdhanPlanner.plan(
            now: _now(),
            location: loc,
            calc: _repo.calc,
            adhan: adhan,
            max: _seasonal?.adhanRoom(seasonal.length + reserved) ?? AdhanPlanner.maxAlerts,
          );
    // Make room first: iOS drops alerts above its limit, even for a moment.
    await _seasonal?.clear(keep: seasonal.length);
    try {
      await _scheduler.replaceAll(alerts, adhan);
    } finally {
      await _seasonal?.schedule(seasonal);
    }
    _day = day;
  }
}
