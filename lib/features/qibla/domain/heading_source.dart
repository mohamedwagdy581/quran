import 'package:equatable/equatable.dart';

/// One compass sample.
class HeadingReading extends Equatable {
  const HeadingReading({required this.heading, this.accuracy});

  /// Degrees clockwise from north, where the top of the phone points.
  final double heading;

  /// ± error in degrees, or null when the platform doesn't say.
  final double? accuracy;

  @override
  List<Object?> get props => [heading, accuracy];
}

/// Device compass. Lets the qibla cubit run on a fake stream in tests.
abstract interface class HeadingSource {
  /// Null when the device has no compass sensor at all.
  Stream<HeadingReading>? get readings;
}
