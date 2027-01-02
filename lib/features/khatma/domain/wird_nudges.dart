import '../../../core/routing/app_routes.dart';
import '../../../core/utils/arabic_text.dart';
import '../../seasonal/domain/seasonal_alert.dart';
import '../../seasonal/domain/seasonal_alerts.dart';
import '../data/khatma_repo.dart';
import 'khatma_plan.dart';

/// Evening alerts for a wird that is still unread. They are dated, not
/// repeating, so reading the wird takes tonight's away. Call [refresh] on app
/// start, when it comes back, and after the khatma or the choice changes.
class WirdNudges {
  WirdNudges(this._repo, this._scheduler, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final KhatmaRepo _repo;
  final SeasonalScheduler _scheduler;
  final DateTime Function() _now;

  /// Evenings planned ahead for someone who does not open the app.
  static const maxAlerts = 7;

  Future<void> _last = Future.value();

  /// Alerts other planners must leave room for on iOS.
  int get reserved => _repo.nudge.enabled ? maxAlerts : 0;

  /// Refreshes run one at a time, so two of them never mix their alerts.
  Future<void> refresh() => _last = _last.catchError((_) {}).then((_) => _run());

  Future<void> _run() async {
    final n = _repo.nudge;
    final alerts = n.enabled
        ? plan(now: _now(), plan: _repo.load(), hour: n.hour, minute: n.minute)
        : const <SeasonalAlert>[];
    await _scheduler.clear(keep: alerts.length);
    await _scheduler.schedule(alerts);
  }

  static List<SeasonalAlert> plan({
    required DateTime now,
    required KhatmaPlan? plan,
    required int hour,
    required int minute,
  }) {
    if (plan == null || plan.finished) return const [];
    final pages = plan.pagesOf(plan.nextDay);
    final out = <SeasonalAlert>[];
    // Days read ahead are at most the whole khatma.
    for (var i = 0; i <= plan.days && out.length < maxAlerts; i++) {
      final at = DateTime(now.year, now.month, now.day + i, hour, minute);
      if (!at.isAfter(now)) continue;
      // Someone catching up has read today, even if a wird is still due.
      if (plan.lastRead == KhatmaPlan.dateOnly(at) || plan.behind(at) == 0) continue;
      out.add(SeasonalAlert(
        at: at,
        title: 'لم تُكمل ورد اليوم بعد 📖',
        body: 'من صفحة ${ArabicText.digits(pages.from)} إلى ${ArabicText.digits(pages.to)}، أكمله قبل أن تنام',
        route: AppRoutes.khatma,
      ));
    }
    return out;
  }
}
