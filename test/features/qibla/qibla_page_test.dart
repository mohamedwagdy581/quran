import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/features/qibla/view/cubit/qibla_cubit.dart';
import 'package:quran/features/qibla/view/pages/mosques_page.dart';
import 'package:quran/features/qibla/view/pages/qibla_page.dart';
import 'package:quran/features/qibla/view/sections/qibla_compass_section.dart';
import 'package:quran/features/qibla/view/sections/qibla_no_compass_section.dart';
import 'package:quran/features/qibla/view/sections/qibla_no_location_section.dart';
import 'package:quran/features/qibla/view/widgets/calibration_hint.dart';
import 'package:quran/features/qibla/view/widgets/qibla_compass.dart';

import 'qibla_fakes.dart';

Widget _app(Widget home) => MaterialApp(
  builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
  home: home,
);

/// Unmounts the tree, then closes the cubit without awaiting it in the fake
/// zone (its broadcast stream only finishes closing once microtasks run).
Future<void> _dispose(WidgetTester tester, QiblaCubit cubit) async {
  await tester.pumpWidget(const SizedBox());
  unawaited(cubit.close());
  await tester.pump();
}

void main() {
  testWidgets('live compass: turn hint, then aligned, location under title', (tester) async {
    // Tall phone so the whole ListView is built.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final src = FakeHeadingSource();
    final cubit = QiblaCubit(location: () => cairo, headings: src);
    await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const QiblaView())));
    await cubit.load();
    await tester.pump();

    final q = cubit.state.qibla;
    src.emit(q - 90);
    await tester.pumpAndSettle();
    expect(find.byType(QiblaCompass), findsOneWidget);
    expect(find.text(QiblaCompassSection.turnText), findsOneWidget);
    expect(find.text('القبلة'), findsOneWidget);
    expect(find.text('القاهرة'), findsOneWidget);
    expect(find.text('زاوية القبلة'), findsOneWidget);
    expect(find.text('المسافة إلى مكة'), findsOneWidget);
    expect(find.textContaining('كم'), findsWidgets);

    src.emit(q + 2);
    await tester.pumpAndSettle();
    expect(find.text(QiblaCompassSection.alignedText), findsOneWidget);
    expect(tester.widget<QiblaCompass>(find.byType(QiblaCompass)).aligned, isTrue);

    // Poor accuracy -> prominent calibration hint.
    src.emit(q + 2, accuracy: 45);
    await tester.pumpAndSettle();
    expect(tester.widget<CalibrationHint>(find.byType(CalibrationHint)).prominent, isTrue);

    await _dispose(tester, cubit);
  });

  testWidgets('no compass shows static angle and instructions', (tester) async {
    final cubit = QiblaCubit(location: () => cairo, headings: FakeHeadingSource(hasSensor: false));
    await cubit.load();
    await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const QiblaView())));
    await tester.pump();
    expect(find.text(QiblaNoCompassSection.title), findsOneWidget);
    expect(find.byType(QiblaCompass), findsNothing);
    await _dispose(tester, cubit);
  });

  testWidgets('no location shows the pick-location button', (tester) async {
    final cubit = QiblaCubit(location: () => null, headings: FakeHeadingSource());
    await cubit.load();
    await tester.pumpWidget(_app(BlocProvider.value(value: cubit, child: const QiblaView())));
    await tester.pump();
    expect(find.byType(QiblaNoLocationSection), findsOneWidget);
    expect(find.text(QiblaNoLocationSection.button), findsOneWidget);
    await _dispose(tester, cubit);
  });

  testWidgets('mosques: opens the Maps search, shows a snackbar on failure', (tester) async {
    final opened = <String>[];
    var result = true;
    await tester.pumpWidget(
      _app(
        MosquesView(
          openUrl: (u) async {
            opened.add(u);
            return result;
          },
        ),
      ),
    );
    await tester.tap(find.text(MosquesView.nearbyLabel));
    await tester.pump();
    expect(opened.single, contains('maps/search/?api=1&query='));
    expect(find.text(MosquesView.failMessage), findsNothing);

    result = false;
    await tester.tap(find.text(MosquesView.haramLabel));
    await tester.pump();
    expect(opened.last, contains('maps/dir/?api=1'));
    expect(find.text(MosquesView.failMessage), findsOneWidget);
  });
}
