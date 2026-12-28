import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/domain/models/adhan_settings.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/prayer.dart';
import 'package:quran/features/prayer/domain/models/prayer_location.dart';
import 'package:quran/features/prayer/view/cubit/prayer_home_cubit.dart';
import 'package:quran/features/prayer/view/sections/next_prayer_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<PrefsStorage> show(WidgetTester tester, {String city = 'القاهرة', double scale = 1}) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = await PrefsStorage.create();
    final cubit = AppSettingsCubit(storage);
    addTearDown(cubit.close);
    final now = DateTime(2026, 12, 28, 10);
    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
        home: Scaffold(
          body: ListView(padding: const EdgeInsets.all(16), children: [
            NextPrayerCard(
              state: PrayerHomeState(
                location: PrayerLocation(name: city, lat: 30, lng: 31),
                calc: const CalcSettings(),
                adhan: const AdhanSettings(),
                now: now,
                next: (prayer: Prayer.dhuhr, at: DateTime(2026, 12, 28, 11, 56)),
              ),
              onLocationChanged: () {},
            ),
          ]),
        ),
      ),
    ));
    return storage;
  }

  testWidgets('a tap switches Hijri and Gregorian, and is remembered', (tester) async {
    final semantics = tester.ensureSemantics();
    final storage = await show(tester);
    expect(find.text('١٩ رجب ١٤٤٨ هـ'), findsOneWidget);
    final button = find.bySemanticsLabel(RegExp('تغيير التاريخ لميلادي'));
    expect(button, findsOneWidget);
    expect(tester.getSize(button).height, greaterThanOrEqualTo(48));

    await tester.tap(find.text('١٩ رجب ١٤٤٨ هـ'));
    await tester.pumpAndSettle();
    expect(find.text('٢٨ ديسمبر ٢٠٢٦'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('تغيير التاريخ لهجري')), findsOneWidget);
    expect(AppSettingsCubit(storage).state.gregorianDate, isTrue);

    await tester.tap(find.text('٢٨ ديسمبر ٢٠٢٦'));
    await tester.pumpAndSettle();
    expect(find.text('١٩ رجب ١٤٤٨ هـ'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the date and the time sit at the far edge of the card', (tester) async {
    await show(tester, scale: .5);
    final card = tester.getRect(find.byType(NextPrayerCard));
    expect(tester.getRect(find.byIcon(Icons.swap_horiz)).left, closeTo(card.left + 16, 1));
    expect(tester.getRect(find.textContaining('١١:٥٦')).left, closeTo(card.left + 16, 1));
  });

  testWidgets('fits 320 px with a long city name and large text', (tester) async {
    await show(tester, city: 'مدينة السادس من أكتوبر الجديدة', scale: 1.6);
    expect(tester.takeException(), isNull);
  });
}
