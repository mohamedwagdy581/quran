import 'package:equatable/equatable.dart';

import 'fasting_planner.dart';
import 'ramadan_planner.dart';

/// The user's fasting and Ramadan reminder choices. Everything is off by default.
class SeasonalSettings extends Equatable {
  const SeasonalSettings({
    this.fasting = const {},
    this.hour = 21,
    this.minute = 0,
    this.ramadan = const RamadanAlertSettings(),
  });

  final Set<FastingKind> fasting;

  /// Time of the fasting reminders, on the evening before.
  final int hour, minute;
  final RamadanAlertSettings ramadan;

  SeasonalSettings copyWith({Set<FastingKind>? fasting, int? hour, int? minute, RamadanAlertSettings? ramadan}) =>
      SeasonalSettings(
        fasting: fasting ?? this.fasting,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        ramadan: ramadan ?? this.ramadan,
      );

  Map<String, Object?> toJson() => {
        'fasting': [for (final k in fasting) k.name],
        'h': hour,
        'm': minute,
        'ramadan': ramadan.toJson(),
      };

  factory SeasonalSettings.fromJson(Map<dynamic, dynamic> j) {
    final h = j['h'], m = j['m'], f = j['fasting'];
    final names = FastingKind.values.asNameMap();
    return SeasonalSettings(
      fasting: {if (f is List) for (final n in f) ?names[n]},
      hour: h is int && h >= 0 && h < 24 ? h : 21,
      minute: m is int && m >= 0 && m < 60 ? m : 0,
      ramadan: RamadanAlertSettings.fromJson(j['ramadan']),
    );
  }

  @override
  List<Object?> get props => [fasting, hour, minute, ramadan];
}
