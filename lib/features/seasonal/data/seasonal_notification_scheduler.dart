import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/notifications/local_notifications.dart';
import '../domain/seasonal_alert.dart';
import '../domain/seasonal_alerts.dart';

/// [SeasonalScheduler] on the shared [LocalNotifications] plugin. Ids 300..399,
/// or 200..299 for the unread wird.
class SeasonalNotificationScheduler implements SeasonalScheduler {
  SeasonalNotificationScheduler(this._n)
      : _firstId = 300,
        _details = _seasonalDetails;

  SeasonalNotificationScheduler.wird(this._n)
      : _firstId = 200,
        _details = _wirdDetails;

  final LocalNotifications _n;
  final int _firstId;
  final NotificationDetails _details;

  /// The weekly Monday/Thursday reminder of 1.0.4 and earlier.
  static const _oldIds = {40, 41};

  static const _seasonalDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'seasonal_reminders',
      'تنبيهات الصيام ورمضان',
      groupKey: LocalNotifications.remindersGroup,
      channelDescription: 'صيام السنة والسحور والإفطار والتراويح',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _wirdDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'wird_nudge',
      'الورد غير المكتمل',
      groupKey: LocalNotifications.remindersGroup,
      channelDescription: 'تذكير مسائي إن لم يُقرأ ورد الختمة',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> clear({int keep = 0}) async {
    await _n.ready();
    for (final p in await _n.plugin.pendingNotificationRequests()) {
      if ((_firstId == 300 && _oldIds.contains(p.id)) || (p.id >= _firstId + keep && p.id < _firstId + 100)) {
        await _n.plugin.cancel(id: p.id);
      }
    }
  }

  @override
  Future<void> schedule(List<SeasonalAlert> alerts) async {
    if (alerts.isEmpty) return;
    await _n.ready();
    final mode = await _n.scheduleMode();
    for (final (i, a) in alerts.indexed) {
      await LocalNotifications.ifStillAhead(a.at, () => _n.plugin.zonedSchedule(
        id: _firstId + i,
        title: a.title,
        body: a.body,
        payload: a.route,
        scheduledDate: tz.TZDateTime.from(a.at, tz.local),
        androidScheduleMode: mode,
        notificationDetails: _details,
      ));
    }
  }
}
