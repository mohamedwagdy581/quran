import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app/my_app.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/core/routing/app_router.dart';
import 'package:quran/core/routing/app_routes.dart';
import 'package:quran/features/sebha/view/widgets/counter_button.dart';

/// Runs the real app on a device or simulator:
/// `flutter test integration_test -d <device>`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Screens with live countdowns never "settle", so wait for what we expect.
  Future<void> waitFor(WidgetTester t, Finder f, {int seconds = 15}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (f.evaluate().isNotEmpty) return;
    }
    fail('Not found after ${seconds}s: $f');
  }

  Future<void> go(WidgetTester t, String route, Finder expected) async {
    appRouter.go(route);
    await waitFor(t, expected);
    expect(t.takeException(), isNull, reason: route);
  }

  testWidgets('main flows', (t) async {
    final start = DateTime.now();
    await AppDI.init();
    await t.pumpWidget(const MyApp());
    await waitFor(t, find.byType(NavigationDestination));
    await AppDI.quranRepo.getSurahs();
    debugPrint('PERF startup to first screen + Mushaf parsed: ${DateTime.now().difference(start).inMilliseconds} ms');

    // Quran: search, then read.
    await go(t, AppRoutes.quranSearch, find.byType(TextField));
    await t.enterText(find.byType(TextField), 'الرحمن');
    await waitFor(t, find.textContaining('نتيجة'));

    final readStart = DateTime.now();
    await go(t, AppRoutes.read(2), find.byTooltip('استمع إلى السورة'));
    debugPrint('PERF open Al-Baqarah: ${DateTime.now().difference(readStart).inMilliseconds} ms');
    await t.fling(find.byType(Scrollable).last, const Offset(0, -3000), 4000);
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);

    await go(t, AppRoutes.readPage(300), find.byType(Scrollable));
    await go(t, AppRoutes.khatma, find.text('الختمة'));

    // Azkar, tasbeeh, prayer.
    await go(t, AppRoutes.azkar, find.textContaining('الصباح'));
    await go(t, AppRoutes.sebha, find.byType(CounterButton));
    await t.tap(find.byType(CounterButton));
    await t.pump(const Duration(milliseconds: 300));
    await go(t, AppRoutes.prayer, find.widgetWithText(AppBar, 'الصلاة'));
    await go(t, AppRoutes.hijri, find.byType(Scaffold));
    await go(t, AppRoutes.dateConverter, find.text('هجري إلى ميلادي'));
    await go(t, AppRoutes.zakat, find.byType(Scaffold));
    await go(t, AppRoutes.seasonalAlerts, find.text('الأيام البيض'));

    // Settings → about → sources.
    await go(t, AppRoutes.settings, find.text('المظهر'));
    await t.scrollUntilVisible(find.text('المصادر'), 300, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.text('المصادر'));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('المصادر'));
    await waitFor(t, find.textContaining('QuranEnc'));
    expect(t.takeException(), isNull);
  });
}
