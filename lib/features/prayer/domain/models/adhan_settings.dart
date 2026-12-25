import 'package:equatable/equatable.dart';

import 'muezzin.dart';
import 'prayer.dart';

/// How a prayer is announced.
enum AdhanMode {
  full('أذان بصوت مؤذن', 'الأذان كامل بصوت المؤذن اللي تختاره'),
  custom('أذان من موبايلك', 'اختار أي ملف صوت عندك'),
  notification('إشعار', 'إشعار بصوت الموبايل العادي'),
  silent('صامت', 'إشعار من غير صوت');

  const AdhanMode(this.label, this.hint);
  final String label, hint;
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
    this.mode = AdhanMode.full,
    this.muezzinId,
    this.fajrMuezzinId,
    this.downloads = const {},
    this.custom,
    this.preAlertMinutes = 0,
    this.perPrayer = const {Prayer.fajr: true, Prayer.dhuhr: true, Prayer.asr: true, Prayer.maghrib: true, Prayer.isha: true},
  });

  static const preAlertChoices = [0, 5, 10, 15, 20, 30];

  /// Master switch; turned on after the user allows notifications.
  final bool active;
  final AdhanMode mode;

  /// Null = the bundled muezzin.
  final String? muezzinId;

  /// Null = the same muezzin as the other prayers.
  final String? fajrMuezzinId;

  /// Downloaded recordings: [Muezzin.id] → the sound the OS plays.
  final Map<String, String> downloads;

  /// Used by [AdhanMode.custom].
  final CustomAdhan? custom;

  /// Minutes before the adhan for a heads-up; 0 = off.
  final int preAlertMinutes;
  final Map<Prayer, bool> perPrayer;

  bool isOn(Prayer p) => active && p.hasAdhan && (perPrayer[p] ?? true);

  bool isAvailable(Muezzin m) => m.isBundled || downloads.containsKey(m.id);

  /// Who calls the adhan; the bundled muezzin when the chosen recording is gone.
  Muezzin muezzin({bool fajr = false}) {
    for (final id in [if (fajr) fajrMuezzinId, muezzinId]) {
      final m = Muezzin.byId(id);
      if (m != null && isAvailable(m)) return m;
    }
    return Muezzin.bundled;
  }

  /// Mode actually used: falls back to a plain notification when the sound
  /// cannot be played.
  AdhanMode get effectiveMode =>
      (mode == AdhanMode.full && !Muezzin.supported) || (mode == AdhanMode.custom && custom == null)
          ? AdhanMode.notification
          : mode;

  /// Without the recording [id].
  AdhanSettings withoutDownload(String id) => copyWith(
        downloads: {...downloads}..remove(id),
        muezzinId: muezzinId == id ? () => null : null,
        fajrMuezzinId: fajrMuezzinId == id ? () => null : null,
      );

  AdhanSettings copyWith({bool? active, AdhanMode? mode, String? Function()? muezzinId, String? Function()? fajrMuezzinId, Map<String, String>? downloads, CustomAdhan? custom, int? preAlertMinutes, Map<Prayer, bool>? perPrayer}) =>
      AdhanSettings(
        active: active ?? this.active,
        mode: mode ?? this.mode,
        muezzinId: muezzinId != null ? muezzinId() : this.muezzinId,
        fajrMuezzinId: fajrMuezzinId != null ? fajrMuezzinId() : this.fajrMuezzinId,
        downloads: downloads ?? this.downloads,
        custom: custom ?? this.custom,
        preAlertMinutes: preAlertMinutes ?? this.preAlertMinutes,
        perPrayer: perPrayer ?? this.perPrayer,
      );

  Map<String, Object?> toJson() => {
        'active': active,
        'mode': mode.name,
        'muezzin': muezzinId,
        'fajr': fajrMuezzinId,
        'downloads': downloads,
        'custom': custom?.toJson(),
        'pre': preAlertMinutes,
        'per': {for (final e in perPrayer.entries) e.key.name: e.value},
      };

  static AdhanSettings fromJson(Object? j) {
    if (j is! Map) return const AdhanSettings();
    final per = j['per'];
    final pre = j['pre'];
    final downloads = j['downloads'];
    return AdhanSettings(
      active: j['active'] == true,
      mode: AdhanMode.values.where((m) => m.name == j['mode']).firstOrNull ?? AdhanMode.notification,
      muezzinId: j['muezzin'] is String ? j['muezzin'] as String : null,
      fajrMuezzinId: j['fajr'] is String ? j['fajr'] as String : null,
      downloads: {
        if (downloads is Map)
          for (final e in downloads.entries)
            if (e.key is String && e.value is String) e.key as String: e.value as String,
      },
      custom: CustomAdhan.fromJson(j['custom']),
      preAlertMinutes: pre is int && preAlertChoices.contains(pre) ? pre : 0,
      perPrayer: {
        for (final p in Prayer.values.where((p) => p.hasAdhan))
          p: per is Map && per[p.name] is bool ? per[p.name] as bool : true,
      },
    );
  }

  @override
  List<Object?> get props => [active, mode, muezzinId, fajrMuezzinId, downloads, custom, preAlertMinutes, perPrayer];
}
