import 'adhan_planner.dart';
import 'repos/prayer_repo.dart';

/// Keeps the OS's prayer alerts in line with the saved settings.
/// Call [refresh] on app start and after any prayer setting changes.
class PrayerAlerts {
  PrayerAlerts(this._repo, this._scheduler, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final PrayerRepo _repo;
  final AdhanScheduler _scheduler;
  final DateTime Function() _now;

  Future<void> refresh() async {
    final loc = _repo.location;
    final adhan = _repo.adhan;
    final alerts = loc == null
        ? const <PrayerAlert>[]
        : AdhanPlanner.plan(now: _now(), location: loc, calc: _repo.calc, adhan: adhan);
    await _scheduler.replaceAll(alerts, adhan);
  }
}
