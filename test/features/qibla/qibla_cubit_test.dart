import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/prayer/domain/prayer_calculator.dart';
import 'package:quran/features/qibla/view/cubit/qibla_cubit.dart';
import 'package:quran/features/qibla/view/cubit/qibla_state.dart';

import 'qibla_fakes.dart';

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('no location -> noLocation, then reload after picking one', () async {
    PrayerLocation? loc;
    final src = FakeHeadingSource();
    final cubit = QiblaCubit(location: () => loc, headings: src);
    await cubit.load();
    expect(cubit.state.status, QiblaStatus.noLocation);
    expect(cubit.state.aligned, isFalse);

    loc = cairo;
    await cubit.load();
    expect(cubit.state.status, QiblaStatus.loading);
    expect(cubit.state.location, cairo);
    await cubit.close();
  });

  test('qibla angle and distance come from PrayerCalculator', () async {
    final cubit = QiblaCubit(location: () => cairo, headings: FakeHeadingSource());
    await cubit.load();
    expect(cubit.state.qibla, closeTo(PrayerCalculator.qibla(cairo), 1e-9));
    expect(cubit.state.qibla, closeTo(136, 2));
    expect(cubit.state.distanceKm, closeTo(PrayerCalculator.distanceToMakkahKm(cairo), 1e-9));
    await cubit.close();
  });

  test('readings drive heading, relative angle and alignment', () async {
    final src = FakeHeadingSource();
    final cubit = QiblaCubit(location: () => cairo, headings: src);
    await cubit.load();
    final q = cubit.state.qibla;

    src.emit(q - 40);
    await _flush();
    expect(cubit.state.status, QiblaStatus.ready);
    expect(cubit.state.relative, closeTo(40, 1e-9));
    expect(cubit.state.aligned, isFalse);

    src.emit(q + 4);
    await _flush();
    expect(cubit.state.relative, closeTo(-4, 1e-9));
    expect(cubit.state.aligned, isTrue);

    src.emit(q + 400); // 40° past, given > 360
    await _flush();
    expect(cubit.state.heading, closeTo(q + 40, 1e-9));
    expect(cubit.state.relative, closeTo(-40, 1e-9));
    await cubit.close();
  });

  test('wrap-around: heading 358 vs qibla 2 is aligned', () {
    const s = QiblaState(status: QiblaStatus.ready, location: cairo, qibla: 2, heading: 358);
    expect(s.relative, 4);
    expect(s.aligned, isTrue);
    expect(const QiblaState(status: QiblaStatus.ready, qibla: 2, heading: 350).aligned, isFalse);
    // Not aligned unless the compass is live.
    expect(const QiblaState(status: QiblaStatus.noCompass, qibla: 2, heading: 2).aligned, isFalse);
  });

  test('poor accuracy asks for calibration', () async {
    final src = FakeHeadingSource();
    final cubit = QiblaCubit(location: () => cairo, headings: src);
    await cubit.load();
    src.emit(10, accuracy: 45);
    await _flush();
    expect(cubit.state.needsCalibration, isTrue);
    src.emit(10, accuracy: 15);
    await _flush();
    expect(cubit.state.needsCalibration, isFalse);
    await cubit.close();
  });

  test('no sensor (null stream) -> noCompass with static qibla', () async {
    final cubit = QiblaCubit(location: () => cairo, headings: FakeHeadingSource(hasSensor: false));
    await cubit.load();
    expect(cubit.state.status, QiblaStatus.noCompass);
    expect(cubit.state.qibla, closeTo(136, 2));
    await cubit.close();
  });

  test('stream error -> noCompass', () async {
    final src = FakeHeadingSource();
    final cubit = QiblaCubit(location: () => cairo, headings: src);
    await cubit.load();
    src.controller.addError(Exception('no sensor'));
    await _flush();
    expect(cubit.state.status, QiblaStatus.noCompass);
    await cubit.close();
  });

  test('no reading before the timeout -> noCompass, a late reading recovers', () async {
    final src = FakeHeadingSource();
    final cubit = QiblaCubit(
      location: () => cairo,
      headings: src,
      firstReadingTimeout: const Duration(milliseconds: 10),
    );
    await cubit.load();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(cubit.state.status, QiblaStatus.noCompass);
    src.emit(90);
    await _flush();
    expect(cubit.state.status, QiblaStatus.ready);
    await cubit.close();
  });
}
