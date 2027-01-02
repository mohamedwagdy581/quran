import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/notifications/local_notifications.dart';
import '../../domain/adhan_planner.dart';
import '../../domain/adhan_sound_picker.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/muezzin.dart';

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
  static NotificationDetails details(AdhanSettings s, {required bool preAlert, bool fajr = false, String body = ''}) {
    if (preAlert) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('prayer_pre', 'تنبيه قبل الصلاة',
            groupKey: LocalNotifications.prayerGroup,
            channelDescription: 'تنبيه قبل الأذان بدقائق', importance: Importance.high, priority: Priority.high),
        iOS: DarwinNotificationDetails(),
      );
    }
    final mode = s.effectiveMode;
    if (mode == AdhanMode.silent) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('adhan_silent', 'الأذان (صامت)',
            groupKey: LocalNotifications.prayerGroup,
            importance: Importance.defaultImportance, playSound: false, enableVibration: false),
        iOS: DarwinNotificationDetails(presentSound: false),
      );
    }
    final custom = s.custom;
    if (mode == AdhanMode.custom && custom != null) {
      return NotificationDetails(
        android: AndroidNotificationDetails(
          _soundChannelId(custom.sound),
          'الأذان (${custom.name})',
          groupKey: LocalNotifications.prayerGroup,
          importance: Importance.max,
          priority: Priority.max,
          category: AndroidNotificationCategory.alarm,
          sound: UriAndroidNotificationSound(custom.sound),
          audioAttributesUsage: AudioAttributesUsage.alarm,
        ),
        iOS: DarwinNotificationDetails(sound: custom.sound),
      );
    }
    if (mode != AdhanMode.full) {
      return const NotificationDetails(
        android: AndroidNotificationDetails('adhan_notify', 'الأذان (إشعار)',
            groupKey: LocalNotifications.prayerGroup,
            importance: Importance.max, priority: Priority.max, category: AndroidNotificationCategory.alarm),
        iOS: DarwinNotificationDetails(),
      );
    }
    final m = s.muezzin(fajr: fajr);
    final sound = s.downloads[m.id];
    return NotificationDetails(
      android: AndroidNotificationDetails(
        m.isBundled ? 'adhan_full_${m.id}' : _soundChannelId(sound!),
        'الأذان (${m.name})',
        groupKey: LocalNotifications.prayerGroup,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        styleInformation: BigTextStyleInformation(body),
        sound: m.isBundled ? RawResourceAndroidNotificationSound(m.resource) : UriAndroidNotificationSound(sound!),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// [body] plus the credit IslamHouse asks for.
  static String credited(String body, AdhanSettings s, {required bool preAlert, required bool fajr}) =>
      preAlert || s.effectiveMode != AdhanMode.full
          ? body
          : '$body\nبصوت ${s.muezzin(fajr: fajr).name} · المصدر: ${Muezzin.source}';

  static String _soundChannelId(String sound) => '$_customChannel${Uri.parse(sound).pathSegments.lastOrNull}';

  /// [s] without the sounds that were deleted from the phone: a missing own
  /// file becomes a plain notification, a missing muezzin the bundled one.
  Future<AdhanSettings> _playable(AdhanSettings s) async {
    final custom = s.custom;
    if (s.mode == AdhanMode.custom && custom != null && !await _sounds.exists(custom)) {
      return s.copyWith(mode: AdhanMode.notification);
    }
    if (s.mode == AdhanMode.full) {
      for (final id in {s.muezzinId, s.fajrMuezzinId}.nonNulls) {
        final sound = s.downloads[id];
        if (sound != null && !await _sounds.exists(CustomAdhan(sound: sound, name: id))) s = s.withoutDownload(id);
      }
    }
    return s;
  }

  /// Each sound file has its own channel; drop those of deleted files.
  Future<void> _dropOldChannels(AdhanSettings s) async {
    final android = _n.plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final custom = s.custom;
    final keep = {if (custom != null) _soundChannelId(custom.sound), ...s.downloads.values.map(_soundChannelId)};
    for (final c in await android?.getNotificationChannels() ?? const <AndroidNotificationChannel>[]) {
      if (c.id.startsWith(_customChannel) && !keep.contains(c.id)) {
        await android?.deleteNotificationChannel(channelId: c.id);
      }
    }
  }

  @override
  Future<void> preview(AdhanSettings settings) async {
    await _n.ready();
    await _n.plugin.cancel(id: _previewId); // stops one still playing
    final playable = await _playable(settings);
    final body = credited('اسحب الإشعار لإيقاف الصوت', playable, preAlert: false, fajr: false);
    await _n.plugin.show(
      id: _previewId,
      title: 'تجربة تنبيه الأذان',
      body: body,
      payload: _route,
      notificationDetails: details(playable, preAlert: false, body: body),
    );
  }

  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async {
    await _n.ready();
    // Scheduling an id again replaces it. Only the ids no longer needed are
    // removed, so closing the app halfway never leaves a day without adhan.
    final now = DateTime.now();
    final replaced = {for (final a in alerts) if (a.at.isAfter(now)) a.id};
    final pending = await _n.plugin.pendingNotificationRequests();
    for (final p in pending.where((p) => p.id >= AdhanPlanner.firstId && p.id < AdhanPlanner.firstId + 100)) {
      if (!replaced.contains(p.id)) await _n.plugin.cancel(id: p.id);
    }
    await _dropOldChannels(settings);
    if (alerts.isEmpty) return;
    final playable = await _playable(settings);
    final mode = await _n.scheduleMode();
    for (final a in alerts) {
      final body = credited(a.body, playable, preAlert: a.preAlert, fajr: a.fajr);
      await LocalNotifications.ifStillAhead(a.at, () => _n.plugin.zonedSchedule(
        id: a.id,
        title: a.title,
        body: body,
        payload: _route,
        scheduledDate: tz.TZDateTime.from(a.at, tz.local),
        androidScheduleMode: mode,
        notificationDetails: details(playable, preAlert: a.preAlert, fajr: a.fajr, body: body),
      ));
    }
  }
}
