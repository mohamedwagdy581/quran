import 'package:equatable/equatable.dart';

import '../../../prayer/domain/models/prayer_location.dart';
import '../../domain/qibla_math.dart';

enum QiblaStatus {
  /// Waiting for location / first compass reading.
  loading,

  /// No saved location: ask the user to pick one.
  noLocation,

  /// Device has no (working) compass: show the static angle.
  noCompass,

  /// Live compass.
  ready,
}

class QiblaState extends Equatable {
  const QiblaState({
    this.status = QiblaStatus.loading,
    this.location,
    this.qibla = 0,
    this.distanceKm = 0,
    this.heading = 0,
    this.accuracy,
  });

  final QiblaStatus status;
  final PrayerLocation? location;

  /// Qibla bearing, degrees from true north.
  final double qibla;
  final double distanceKm;

  /// Where the top of the phone points, degrees from north, [0, 360).
  final double heading;

  /// ± degrees, null when unknown.
  final double? accuracy;

  /// Signed turn needed, (-180, 180]; positive = turn right.
  double get relative => QiblaMath.relative(qibla, heading);

  bool get aligned => status == QiblaStatus.ready && QiblaMath.isAligned(qibla, heading);

  bool get needsCalibration => QiblaMath.isPoorAccuracy(accuracy);

  QiblaState copyWith({QiblaStatus? status, double? heading, double? accuracy}) => QiblaState(
    status: status ?? this.status,
    location: location,
    qibla: qibla,
    distanceKm: distanceKm,
    heading: heading ?? this.heading,
    accuracy: accuracy ?? this.accuracy,
  );

  @override
  List<Object?> get props => [status, location, qibla, distanceKm, heading, accuracy];
}
