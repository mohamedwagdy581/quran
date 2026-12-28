import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The one notifications plugin of the app, set up on first use.
/// Shared by daily reminders and prayer alerts.
class LocalNotifications {
  LocalNotifications({this.onOpen});

  /// Every Android notification needs a group: Android 16 bundles ungrouped
  /// ones by itself and mutes each new one that joins, so an adhan would be
  /// silent while an older alert is still in the shade.
  static const prayerGroup = 'prayer', remindersGroup = 'reminders';

  /// Called with a notification's payload (a route) when the user taps it.
  final void Function(String route)? onOpen;

  final plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> ready() => _ready ??= () async {
        tz_data.initializeTimeZones();
        try {
          final info = await FlutterTimezone.getLocalTimezone();
          tz.setLocalLocation(tz.getLocation(info.identifier));
        } catch (_) {
          // Unknown zone name: keep UTC rather than fail scheduling.
        }
        await plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
          ),
          onDidReceiveNotificationResponse: (r) {
            final route = r.payload;
            if (route != null && route.isNotEmpty) onOpen?.call(route);
          },
        );
      }();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  /// Asks the OS for permission to show notifications.
  Future<bool> requestPermission() async {
    await ready();
    if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
    return await plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, sound: true, badge: true) ??
        false;
  }

  /// Android 12+: whether alarms may fire at the exact minute. Always true on iOS.
  Future<bool> canScheduleExact() async {
    await ready();
    if (!Platform.isAndroid) return true;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  /// Android: opens the "Alarms & reminders" permission screen.
  Future<void> requestExact() async {
    await ready();
    if (Platform.isAndroid) await _android?.requestExactAlarmsPermission();
  }

  /// Runs [schedule] for an alert at [at], unless that moment has come while
  /// others were being scheduled: the plugin throws for a past date, which
  /// would lose every alert after it.
  static Future<void> ifStillAhead(DateTime at, Future<void> Function() schedule) async {
    if (!at.isAfter(DateTime.now())) return;
    try {
      await schedule();
    } on ArgumentError {
      // It fell due between the check and the call.
    }
  }

  /// Exact when allowed, otherwise the OS may delay by a few minutes.
  Future<AndroidScheduleMode> scheduleMode() async =>
      await canScheduleExact() ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;
}
