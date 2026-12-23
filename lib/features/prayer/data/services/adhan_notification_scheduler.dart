import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/notifications/local_notifications.dart';
import '../../domain/adhan_planner.dart';
import '../../domain/adhan_sound_picker.dart';
import '../../domain/models/adhan_settings.dart';

class AdhanNotificationScheduler implements AdhanScheduler {
  AdhanNotificationScheduler(this._n, this._sounds);

  final LocalNotifications _n;
  final AdhanSoundPicker _sounds;

  /// Route opened when an alert is tapped.
  static const _route = '/prayer';

  /// Outside the ids the planner hands out.
  static const _previewId = AdhanPlanner.firstId + 99;
  static const _customChannel = 'adhan_custom_';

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
    final custom = s.custom;
    if (mode == AdhanMode.custom && custom != null) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          customChannelId(custom),
          'الأذان (${custom.name})',
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          sound: UriAndroidNotificationSound(custom.sound),
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
        iOS: DarwinNotificationDetails(sound: custom.sound),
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

  static String customChannelId(CustomAdhan c) => '$_customChannel${Uri.parse(c.sound).pathSegments.lastOrNull}';

  /// [s], or a plain notification if the user deleted the picked file.
  Future<AdhanSettings> _playable(AdhanSettings s) async {
    final custom = s.custom;
    if (s.mode != AdhanMode.custom || custom == null || await _sounds.exists(custom)) return s;
    return s.copyWith(mode: AdhanMode.notification);
  }

  /// Each picked file has its own channel; drop those of earlier files.
  Future<void> _dropOldChannels(AdhanSettings s) async {
    final android = _n.plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final custom = s.custom;
    final keep = custom == null ? null : customChannelId(custom);
    for (final c in await android?.getNotificationChannels() ?? const <AndroidNotificationChannel>[]) {
      if (c.id.startsWith(_customChannel) && c.id != keep) await android?.deleteNotificationChannel(channelId: c.id);
    }
  }

  @override
  Future<void> preview(AdhanSettings settings) async {
    await _n.ready();
    await _n.plugin.cancel(id: _previewId); // stops one still playing
    await _n.plugin.show(
      id: _previewId,
      title: 'تجربة تنبيه الأذان',
      body: 'اسحب الإشعار عشان توقف الصوت',
      payload: _route,
      notificationDetails: details(await _playable(settings), preAlert: false),
    );
  }

  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async {
    await _n.ready();
    final pending = await _n.plugin.pendingNotificationRequests();
    for (final p in pending.where((p) => p.id >= AdhanPlanner.firstId && p.id < AdhanPlanner.firstId + 100)) {
      await _n.plugin.cancel(id: p.id);
    }
    await _dropOldChannels(settings);
    if (alerts.isEmpty) return;
    final playable = await _playable(settings);
    final mode = await _n.scheduleMode();
    for (final a in alerts) {
      await _n.plugin.zonedSchedule(
        id: a.id,
        title: a.title,
        body: a.body,
        payload: _route,
        scheduledDate: tz.TZDateTime.from(a.at, tz.local),
        androidScheduleMode: mode,
        notificationDetails: details(playable, preAlert: a.preAlert),
      );
    }
  }
}
