import '../../../core/utils/arabic_text.dart';
import 'models/adhan_settings.dart';
import 'models/calc_settings.dart';
import 'models/prayer.dart';
import 'models/prayer_location.dart';
import 'prayer_calculator.dart';

/// One notification to schedule.
class PrayerAlert {
  const PrayerAlert({required this.id, required this.at, required this.title, required this.body, required this.preAlert, this.fajr = false});

  final int id;
  final DateTime at;
  final String title, body;
  final bool preAlert;

  /// Fajr may have its own muezzin.
  final bool fajr;

  @override
  String toString() => 'PrayerAlert($id, $at, $title)';
}

/// Turns settings into the list of upcoming prayer notifications.
abstract final class AdhanPlanner {
  /// Ids 100..199 are reserved for prayer alerts.
  static const firstId = 100;

  /// iOS keeps at most 64 pending notifications; leave room for reminders.
  /// [plan] gets less when seasonal reminders are on.
  static const maxAlerts = 56;

  static List<PrayerAlert> plan({
    required DateTime now,
    required PrayerLocation location,
    required CalcSettings calc,
    required AdhanSettings adhan,
    int days = 10,
    int max = maxAlerts,
  }) {
    if (!adhan.active) return const [];
    final out = <PrayerAlert>[];
    for (var d = 0; d < days && out.length < max; d++) {
      final times = PrayerCalculator.day(now.add(Duration(days: d)), location, calc);
      for (final p in Prayer.values.where(adhan.isOn)) {
        final at = times[p];
        final name = p.labelOn(at);
        final pre = adhan.preAlertMinutes;
        if (pre > 0) {
          final preAt = at.subtract(Duration(minutes: pre));
          if (preAt.isAfter(now) && out.length < max) {
            out.add(PrayerAlert(
              id: firstId + out.length,
              at: preAt,
              title: 'باقي ${ArabicText.digits(pre)} دقايق على $name',
              body: 'استعد للصلاة · ${location.name}',
              preAlert: true,
            ));
          }
        }
        if (at.isAfter(now) && out.length < max) {
          out.add(PrayerAlert(
            id: firstId + out.length,
            at: at,
            title: 'حان الآن موعد أذان $name',
            body: p == Prayer.fajr ? 'الصلاة خير من النوم · ${location.name}' : location.name,
            preAlert: false,
            fajr: p == Prayer.fajr,
          ));
        }
      }
    }
    return out;
  }
}

/// Puts planned alerts into the OS.
abstract interface class AdhanScheduler {
  Future<bool> requestPermission();
  Future<bool> canScheduleExact();
  Future<void> requestExact();

  /// Cancels every prayer alert and schedules [alerts] with [settings]' sound.
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings);

  /// Shows one alert now, so the user can hear [settings]' sound.
  Future<void> preview(AdhanSettings settings);
}
