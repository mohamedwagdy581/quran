import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../prayer/domain/models/prayer_location.dart';
import '../../../prayer/domain/prayer_calculator.dart';
import '../../domain/heading_source.dart';
import '../../domain/qibla_math.dart';
import 'qibla_state.dart';

class QiblaCubit extends Cubit<QiblaState> {
  QiblaCubit({required this._location, required this._headings, this.firstReadingTimeout = const Duration(seconds: 3)})
    : super(const QiblaState());

  final PrayerLocation? Function() _location;
  final HeadingSource _headings;

  /// No reading within this time means the device has no usable compass
  /// (e.g. the iOS simulator never emits).
  final Duration firstReadingTimeout;

  StreamSubscription<HeadingReading>? _sub;
  Timer? _timeout;

  /// (Re)reads the saved location and (re)starts the compass.
  Future<void> load() async {
    await _stop();
    final loc = _location();
    if (loc == null) {
      emit(const QiblaState(status: QiblaStatus.noLocation));
      return;
    }
    final base = QiblaState(
      location: loc,
      qibla: QiblaMath.normalize(PrayerCalculator.qibla(loc)),
      distanceKm: PrayerCalculator.distanceToMakkahKm(loc),
    );
    final stream = _headings.readings;
    if (stream == null) {
      emit(base.copyWith(status: QiblaStatus.noCompass));
      return;
    }
    emit(base);
    _timeout = Timer(firstReadingTimeout, () {
      if (!isClosed && state.status == QiblaStatus.loading) emit(state.copyWith(status: QiblaStatus.noCompass));
    });
    _sub = stream.listen(
      _onReading,
      onError: (Object _) => _noCompass(),
      onDone: () {
        if (state.status == QiblaStatus.loading) _noCompass();
      },
    );
  }

  void _onReading(HeadingReading r) {
    if (isClosed) return;
    _timeout?.cancel();
    final next = QiblaState(
      status: QiblaStatus.ready,
      location: state.location,
      qibla: state.qibla,
      distanceKm: state.distanceKm,
      heading: QiblaMath.normalize(r.heading),
      accuracy: r.accuracy,
    );
    emit(next);
  }

  void _noCompass() {
    _timeout?.cancel();
    if (!isClosed && state.location != null) emit(state.copyWith(status: QiblaStatus.noCompass));
  }

  Future<void> _stop() async {
    _timeout?.cancel();
    _timeout = null;
    await _sub?.cancel();
    _sub = null;
  }

  @override
  Future<void> close() async {
    await _stop();
    return super.close();
  }
}
