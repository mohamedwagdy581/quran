import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/notifications/local_notifications.dart';
import 'package:quran/features/prayer/data/services/adhan_notification_scheduler.dart';
import 'package:quran/features/prayer/data/services/device_adhan_sound_picker.dart';
import 'package:quran/features/prayer/domain/adhan_planner.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/seasonal/data/seasonal_notification_scheduler.dart';
import 'package:quran/features/seasonal/domain/seasonal_alert.dart';

/// The real schedulers over a pretend notifications plugin.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  late Set<int> pending;
  late List<int> cancelled;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    pending = {};
    cancelled = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      final args = call.arguments;
      switch (call.method) {
        case 'initialize':
          return true;
        case 'pendingNotificationRequests':
          return [for (final id in pending) {'id': id, 'title': '', 'body': '', 'payload': ''}];
        case 'cancel':
          pending.remove((args as Map)['id']);
          cancelled.add(args['id'] as int);
        case 'zonedSchedule':
          pending.add((args as Map)['id'] as int);
        case 'getNotificationChannels':
          return <Object>[];
      }
      return null;
    });
  });
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  final now = DateTime.now();
  SeasonalAlert seasonal(Duration from) => SeasonalAlert(at: now.add(from), title: 't', body: 'b', route: '/prayer');
  PrayerAlert adhan(int id, Duration from) =>
      PrayerAlert(id: id, at: now.add(from), title: 't', body: 'b', preAlert: true);

  test('seasonal: clears its own and the old weekly fast, nothing else', () async {
    pending = {1, 4, 40, 41, 50, 100, 155, 300, 359};
    await SeasonalNotificationScheduler(LocalNotifications()).clear();
    expect(pending, {1, 4, 50, 100, 155});
  });

  test('seasonal: one that fell due meanwhile is skipped, the rest are kept', () async {
    await SeasonalNotificationScheduler(LocalNotifications())
        .schedule([seasonal(const Duration(seconds: -1)), seasonal(const Duration(hours: 1)), seasonal(const Duration(hours: 2))]);
    expect(pending, {301, 302});
  });

  test('wird nudges use their own ids', () async {
    pending = {1, 40, 100, 200, 206, 300};
    final wird = SeasonalNotificationScheduler.wird(LocalNotifications());
    await wird.clear();
    expect(pending, {1, 40, 100, 300});
    await wird.schedule([seasonal(const Duration(hours: 1)), seasonal(const Duration(hours: 2))]);
    expect(pending, {1, 40, 100, 200, 201, 300});
  });

  // The app may be closed at any moment: an alert removed before its
  // replacement is written would be lost until the next launch.
  test('adhan: alerts are replaced in place, only leftovers are removed', () async {
    pending = {4, 100, 101, 102, 103, 300};
    await AdhanNotificationScheduler(LocalNotifications(), const DeviceAdhanSoundPicker()).replaceAll(
      [adhan(100, const Duration(hours: 1)), adhan(101, const Duration(hours: 2))],
      const AdhanSettings(active: true, mode: AdhanMode.notification),
    );
    expect(cancelled, [102, 103]);
    expect(pending, {4, 100, 101, 300});
  });

  test('adhan: switched off, all of them go', () async {
    pending = {4, 100, 101, 300};
    await AdhanNotificationScheduler(LocalNotifications(), const DeviceAdhanSoundPicker())
        .replaceAll(const [], const AdhanSettings());
    expect(pending, {4, 300});
  });

  test('seasonal: those about to be replaced stay meanwhile', () async {
    pending = {41, 100, 300, 301, 302};
    await SeasonalNotificationScheduler(LocalNotifications()).clear(keep: 2);
    expect(pending, {100, 300, 301});
  });

  test('adhan: one that fell due meanwhile is skipped, the rest are kept', () async {
    await AdhanNotificationScheduler(LocalNotifications(), const DeviceAdhanSoundPicker()).replaceAll(
      [adhan(100, const Duration(seconds: -1)), adhan(101, const Duration(hours: 1))],
      const AdhanSettings(active: true, mode: AdhanMode.notification),
    );
    expect(pending, {101});
  });
}
