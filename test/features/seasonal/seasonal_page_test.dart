import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/domain/adhan_planner.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/prayer/domain/prayer_alerts.dart';
import 'package:quran/features/prayer/domain/repos/prayer_repo.dart';
import 'package:quran/features/seasonal/data/seasonal_repo.dart';
import 'package:quran/features/seasonal/domain/fasting_planner.dart';
import 'package:quran/features/seasonal/domain/ramadan_planner.dart';
import 'package:quran/features/seasonal/domain/seasonal_settings.dart';
import 'package:quran/features/seasonal/view/seasonal_alerts_page.dart';
import 'package:quran/features/seasonal/view/seasonal_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeScheduler implements AdhanScheduler {
  bool allow = true, exact = true;
  int refreshes = 0;
  Duration delay = Duration.zero;
  @override
  Future<bool> requestPermission() => Future.delayed(delay, () => allow);
  @override
  Future<bool> canScheduleExact() async => exact;
  @override
  Future<void> requestExact() async => exact = true;
  @override
  Future<void> replaceAll(List<PrayerAlert> alerts, AdhanSettings settings) async => refreshes++;
  @override
  Future<void> preview(AdhanSettings settings) async {}
}

void main() {
  late SeasonalRepo repo;
  late PrayerRepo prayer;
  late FakeScheduler os;
  late SeasonalCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final storage = await PrefsStorage.create();
    repo = SeasonalRepo(storage);
    prayer = PrayerRepoImpl(storage, timeZone: () => 'Africa/Cairo');
    await prayer.setLocation(const PrayerLocation(name: 'القاهرة', lat: 30.04, lng: 31.24));
    os = FakeScheduler();
  });

  Future<void> show(WidgetTester tester, {Size size = const Size(390, 2400), double scale = 1, bool isIOS = false}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Made here, not in setUp, so its futures run on the test's clock.
    cubit = SeasonalCubit(repo, prayer, PrayerAlerts(prayer, os), os);
    addTearDown(cubit.close);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(textDirection: TextDirection.rtl, child: child!),
      ),
      home: BlocProvider.value(key: UniqueKey(), value: cubit, child: SeasonalAlertsView(isIOS: isIOS)),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('all off at first; turning one on saves and reschedules', (tester) async {
    await show(tester);
    final switches = tester.widgetList<Switch>(find.byType(Switch));
    expect(switches, hasLength(8));
    expect(switches.every((s) => !s.value), isTrue);
    expect(find.byType(ChoiceChip), findsNothing);

    await tester.tap(find.text('الأيام البيض'));
    await tester.pumpAndSettle();
    expect(repo.load().fasting, {FastingKind.whiteDays});
    expect(os.refreshes, 1);

    await tester.tap(find.text('الأيام البيض'));
    await tester.pumpAndSettle();
    expect(repo.load().fasting, isEmpty);
    expect(os.refreshes, 2);
  });

  testWidgets('minutes show only while their switch is on', (tester) async {
    await show(tester);
    await tester.tap(find.text('السحور'));
    await tester.pumpAndSettle();
    expect(repo.load().ramadan.suhoorBefore, 60);
    expect(find.byType(ChoiceChip), findsNWidgets(RamadanAlertSettings.suhoorChoices.length));
    expect(find.textContaining('وليس منبّهًا'), findsOneWidget);
    await tester.tap(find.text('٤٥ د'));
    await tester.pumpAndSettle();
    expect(repo.load().ramadan.suhoorBefore, 45);
    await tester.tap(find.text('السحور'));
    await tester.pumpAndSettle();
    expect(repo.load().ramadan.suhoorBefore, isNull);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('refused permission keeps it off and says why, every time', (tester) async {
    os.allow = false;
    await show(tester);
    const why = 'إشعارات التطبيق متوقفة. فعّلها من إعدادات الهاتف';
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('عاشوراء وعرفة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(why), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }
    expect(repo.load().fasting, isEmpty);
    expect(os.refreshes, 0);
  });

  testWidgets('with notifications blocked, one can still be turned off', (tester) async {
    await repo.save(const SeasonalSettings(ramadan: RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15)));
    os.allow = false;
    await show(tester);
    await tester.tap(find.text('السحور'));
    await tester.pumpAndSettle();
    expect(repo.load().ramadan, const RamadanAlertSettings(iftarBefore: 15));
  });

  testWidgets('two quick taps keep both choices', (tester) async {
    os.delay = const Duration(milliseconds: 50);
    await show(tester);
    await tester.tap(find.text('السحور'));
    await tester.tap(find.text('الإفطار'));
    await tester.pumpAndSettle();
    expect(repo.load().ramadan, const RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15));
  });

  testWidgets('no location: Ramadan switches are disabled and say what is missing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await PrefsStorage.create();
    prayer = PrayerRepoImpl(storage, timeZone: () => 'Africa/Cairo');
    await show(tester);
    expect(find.text('حدّد موقعك أولًا'), findsOneWidget);
    expect(tester.widgetList<Switch>(find.byType(Switch)).where((s) => s.onChanged == null), hasLength(4));
  });

  testWidgets('offers exact alarms when Ramadan reminders could be late', (tester) async {
    os.exact = false;
    await show(tester);
    expect(find.text('السماح بالمنبّهات الدقيقة'), findsNothing);
    await tester.tap(find.text('الإفطار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('السماح بالمنبّهات الدقيقة'));
    await tester.pumpAndSettle();
    expect(find.text('السماح بالمنبّهات الدقيقة'), findsNothing);
  });

  testWidgets('iPhone only: asks to open the app every few days', (tester) async {
    await show(tester, isIOS: true);
    expect(find.textContaining('افتح التطبيق كل بضعة أيام'), findsOneWidget);
    await show(tester);
    expect(find.textContaining('افتح التطبيق كل بضعة أيام'), findsNothing);
  });

  testWidgets('fits a 320 px phone with double-size text', (tester) async {
    await repo.save(const SeasonalSettings(
        ramadan: RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15, taraweehAfter: 10, lastTen: true)));
    await show(tester, size: const Size(320, 6000), scale: 2);
    expect(tester.takeException(), isNull);
  });
}
