import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app/my_app.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDI.init();
  });

  // The Mushaf is parsed on a real isolate; finish that outside fake time.
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.runAsync(() => AppDI.quranRepo.getJuzList());
    await tester.pumpWidget(const MyApp());
    // Let futures that resolve outside fake time deliver their results.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows four tabs and switches between them', (tester) async {
    await pumpApp(tester);

    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.text('القرآن الكريم'), findsOneWidget); // Quran tab title

    await tester.tap(find.text('السبحة'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'السبحة'), findsOneWidget);

    await tester.tap(find.text('الصلاة'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'الصلاة'), findsOneWidget);
  });

  testWidgets('opens settings and switches to dark theme', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('الإعدادات').first);
    await tester.pumpAndSettle();
    expect(find.text('المظهر'), findsOneWidget);

    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(AppDI.settingsCubit.state.themeMode, ThemeMode.dark);
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
  });
}
