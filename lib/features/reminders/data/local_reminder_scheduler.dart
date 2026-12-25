import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../core/notifications/local_notifications.dart';
import '../domain/reminder.dart';

/// [ReminderScheduler] on the shared [LocalNotifications] plugin.
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler(this._n);

  final LocalNotifications _n;

  @override
  Future<bool> requestPermission() => _n.requestPermission();

  @override
  Future<void> scheduleDaily(Reminder r) async {
    await _n.ready();
    final weekly = r.kind.weekdays.isNotEmpty;
    final days = weekly ? r.kind.weekdays : [0];
    for (var i = 0; i < days.length; i++) {
      await _schedule(r, r.kind.ids[i], nextAt(tz.TZDateTime.now(tz.local), r.hour, r.minute, weekday: weekly ? days[i] : null),
          weekly ? DateTimeComponents.dayOfWeekAndTime : DateTimeComponents.time);
    }
  }

  /// First [hour]:[minute] after [now], on [weekday] when given.
  static tz.TZDateTime nextAt(tz.TZDateTime now, int hour, int minute, {int? weekday}) {
    var at = tz.TZDateTime(now.location, now.year, now.month, now.day, hour, minute);
    while (!at.isAfter(now) || (weekday != null && at.weekday != weekday)) {
      at = at.add(const Duration(days: 1));
    }
    return at;
  }

  Future<void> _schedule(Reminder r, int id, tz.TZDateTime at, DateTimeComponents repeat) async {
    await _n.plugin.zonedSchedule(
      id: id,
      title: r.kind.title,
      body: r.kind.body,
      payload: r.kind.route,
      scheduledDate: at,
      matchDateTimeComponents: repeat,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminders',
          'التذكيرات اليومية',
          groupKey: LocalNotifications.remindersGroup,
          channelDescription: 'ورد القرآن والأذكار وصيام السنة',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  @override
  Future<void> cancel(ReminderKind kind) async {
    await _n.ready();
    for (final id in kind.ids) {
      await _n.plugin.cancel(id: id);
    }
  }
}
