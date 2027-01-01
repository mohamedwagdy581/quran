import 'package:equatable/equatable.dart';

/// The user's choice of an evening reminder for a wird that is still unread.
class WirdNudge extends Equatable {
  const WirdNudge({this.enabled = false, this.hour = 22, this.minute = 0});

  final bool enabled;
  final int hour, minute;

  WirdNudge copyWith({bool? enabled, int? hour, int? minute}) =>
      WirdNudge(enabled: enabled ?? this.enabled, hour: hour ?? this.hour, minute: minute ?? this.minute);

  Map<String, Object> toJson() => {'on': enabled, 'h': hour, 'm': minute};

  factory WirdNudge.fromJson(Object? json) => switch (json) {
        {'on': final bool on, 'h': final int h, 'm': final int m} => WirdNudge(enabled: on, hour: h, minute: m),
        _ => const WirdNudge(),
      };

  @override
  List<Object?> get props => [enabled, hour, minute];
}
