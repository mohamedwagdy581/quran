import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/features/sebha/data/repos/sebha_repo_impl.dart';
import 'package:quran/features/sebha/view/pages/sebha_page.dart';
import 'package:quran/features/sebha/view/widgets/counter_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDI.init();
  });

  testWidgets('tapping the counter counts and completes a target', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const SebhaPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('سبحان الله'), findsWidgets);
    expect(find.text('٠ / ٣٣'), findsOneWidget);

    final counter = find.byType(CounterButton);
    await tester.ensureVisible(counter);
    await tester.tap(counter);
    await tester.pump();
    expect(find.text('١ / ٣٣'), findsOneWidget);
    expect(find.text('اليوم: ١'), findsOneWidget);

    for (var i = 0; i < 32; i++) {
      await tester.tap(counter);
    }
    await tester.pump();
    expect(find.text('اكتمل ٣٣ ✓'), findsOneWidget);
    expect(find.text('٣٣ / ٣٣'), findsOneWidget);

    // ∞ target hides the goal.
    await tester.tap(find.text('∞'));
    await tester.pumpAndSettle();
    expect(find.text('بدون هدف'), findsOneWidget);

    // Let the debounced save run, then check it reached storage.
    await tester.pump(const Duration(seconds: 1));
    expect(AppDI.storage.getInt(SebhaRepoImpl.kTotal), 33);
  });
}
