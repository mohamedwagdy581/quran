import 'package:equatable/equatable.dart';

import 'prayer.dart';

/// How a prayer is announced.
enum AdhanMode {
  full('أذان كامل', 'صوت الأذان كامل'),
  takbir('تكبيرة', 'أول الأذان بس (الله أكبر)'),
  custom('أذان من موبايلك', 'اختار أي ملف صوت عندك'),
  notification('إشعار', 'إشعار بصوت الموبايل العادي'),
  silent('صامت', 'إشعار من غير صوت');

  const AdhanMode(this.label, this.hint);
  final String label, hint;

  bool get needsAudio => this == full || this == takbir;
}

/// A muezzin recording bundled with the app.
///
/// Files: Android `android/app/src/main/res/raw/<file>.mp3`,
/// iOS `ios/Runner/<file>.caf` (iOS plays at most 30 s of a notification sound).
class Muezzin {
  const Muezzin(this.id, this.name, {required this.fullFile, required this.takbirFile});

  final String id, name, fullFile, takbirFile;

  /// Recordings shipped with the app. Empty until licensed audio is added;
  /// full/takbir modes stay disabled while it is empty.
  static const all = <Muezzin>[];
}

/// A sound file the user picked. [sound] is what the OS plays: a content URI
/// on Android, a file name in `Library/Sounds` on iOS.
class CustomAdhan extends Equatable {
  const CustomAdhan({required this.sound, required this.name});

  final String sound, name;

  Map<String, Object?> toJson() => {'sound': sound, 'name': name};

  static CustomAdhan? fromJson(Object? j) => j is Map && j['sound'] is String && j['name'] is String
      ? CustomAdhan(sound: j['sound'] as String, name: j['name'] as String)
      : null;

  @override
  List<Object?> get props => [sound, name];
}

class AdhanSettings extends Equatable {
  const AdhanSettings({
    this.active = false,
    this.mode = AdhanMode.notification,
    this.muezzinId,
    this.custom,
    this.preAlertMinutes = 0,
    this.perPrayer = const {Prayer.fajr: true, Prayer.dhuhr: true, Prayer.asr: true, Prayer.maghrib: true, Prayer.isha: true},
  });

  static const preAlertChoices = [0, 5, 10, 15, 20, 30];

  /// Master switch; turned on after the user allows notifications.
  final bool active;
  final AdhanMode mode;
  final String? muezzinId;

  /// Used by [AdhanMode.custom].
  final CustomAdhan? custom;

  /// Minutes before the adhan for a heads-up; 0 = off.
  final int preAlertMinutes;
  final Map<Prayer, bool> perPrayer;

  bool isOn(Prayer p) => active && p.hasAdhan && (perPrayer[p] ?? true);

  Muezzin? get muezzin => Muezzin.all.where((m) => m.id == muezzinId).firstOrNull ?? Muezzin.all.firstOrNull;

  /// Mode actually used: audio modes fall back to a plain notification
  /// when their recording is missing.
  AdhanMode get effectiveMode =>
      (mode.needsAudio && muezzin == null) || (mode == AdhanMode.custom && custom == null)
          ? AdhanMode.notification
          : mode;

  AdhanSettings copyWith({bool? active, AdhanMode? mode, String? muezzinId, CustomAdhan? custom, int? preAlertMinutes, Map<Prayer, bool>? perPrayer}) =>
      AdhanSettings(
        active: active ?? this.active,
        mode: mode ?? this.mode,
        muezzinId: muezzinId ?? this.muezzinId,
        custom: custom ?? this.custom,
        preAlertMinutes: preAlertMinutes ?? this.preAlertMinutes,
        perPrayer: perPrayer ?? this.perPrayer,
      );

  Map<String, Object?> toJson() => {
        'active': active,
        'mode': mode.name,
        'muezzin': muezzinId,
        'custom': custom?.toJson(),
        'pre': preAlertMinutes,
        'per': {for (final e in perPrayer.entries) e.key.name: e.value},
      };

  static AdhanSettings fromJson(Object? j) {
    if (j is! Map) return const AdhanSettings();
    final per = j['per'];
    final pre = j['pre'];
    return AdhanSettings(
      active: j['active'] == true,
      mode: AdhanMode.values.where((m) => m.name == j['mode']).firstOrNull ?? AdhanMode.notification,
      muezzinId: j['muezzin'] is String ? j['muezzin'] as String : null,
      custom: CustomAdhan.fromJson(j['custom']),
      preAlertMinutes: pre is int && preAlertChoices.contains(pre) ? pre : 0,
      perPrayer: {
        for (final p in Prayer.values.where((p) => p.hasAdhan))
          p: per is Map && per[p.name] is bool ? per[p.name] as bool : true,
      },
    );
  }

  @override
  List<Object?> get props => [active, mode, muezzinId, custom, preAlertMinutes, perPrayer];
}
