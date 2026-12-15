import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/notifications/local_notifications.dart';
import '../../domain/adhan_planner.dart';
import '../../domain/models/adhan_settings.dart';

class AdhanNotificationScheduler implements AdhanScheduler {
  AdhanNotificationScheduler(this._n);

  final LocalNotifications _n;

  /// Route opened when an alert is tapped.
  static const _route = '/prayer';

  @override
  Future<bool> requestPermission() => _n.requestPermission();

  @override
  Future<bool> canScheduleExact() => _n.canScheduleExact();

  @override
  Future<void> requestExact() => _n.requestExact();

  /// Android channels fix their sound when created, so each mode/muezzin
  /// gets its own channel.
  static NotificationDetails details(AdhanSettings s, {required bool preAlert}) {
    if (preAlert) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('prayer_pre', 'تنبيه قبل الصلاة',
            channelDescription: 'تنبيه قبل الأذان بدقايق', importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      );
    }
    final mode = s.effectiveMode;
    final m = s.muezzin;
    if (mode == AdhanMode.silent) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('adhan_silent', 'الأذان (صامت)',
            importance: Importance.defaultImportance, playSound: false, enableVibration: false),
        iOS: DarwinNotificationDetails(presentSound: false),
      );
    }
    if (mode == AdhanMode.notification || m == null) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('adhan_notify', 'الأذان (إشعار)',
            importance: Importance.max, priority: Priority.max, category: AndroidNotificationCategory.alarm),
        iOS: DarwinNotificationDetails(),
      );
    }
    final file = mode == AdhanMode.full ? m.fullFile : m.takbirFile;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'adhan_${mode.name}_${m.id}',
        'الأذان (${mode.label} · ${m.name})',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        sound: RawResourceAndroidNotificationSound(file),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      iOS: DarwinNotificationDetails(sound: '$file.caf'),
    );
  }

  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async {
    await _n.ready();
    final pending = await _n.plugin.pendingNotificationRequests();
    for (final p in pending.where((p) => p.id >= AdhanPlanner.firstId && p.id < AdhanPlanner.firstId + 100)) {
      await _n.plugin.cancel(id: p.id);
    }
    if (alerts.isEmpty) return;
    final mode = await _n.scheduleMode();
    for (final a in alerts) {
      await _n.plugin.zonedSchedule(
        id: a.id,
        title: a.title,
        body: a.body,
        payload: _route,
        scheduledDate: tz.TZDateTime.from(a.at, tz.local),
        androidScheduleMode: mode,
        notificationDetails: details(settings, preAlert: a.preAlert),
      );
    }
  }
}
