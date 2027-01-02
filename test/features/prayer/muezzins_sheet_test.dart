import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/prayer/data/repos/prayer_repo_impl.dart';
import 'package:quran/features/prayer/domain/prayer_alerts.dart';
import 'package:quran/features/prayer/view/cubit/prayer_settings_cubit.dart';
import 'package:quran/features/prayer/view/widgets/muezzins_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'prayer_alerts_test.dart' show FakeMuezzins, FakeScheduler, FakeSounds;

void main() {
  testWidgets('muezzins sheet: credit, download, choose, Fajr', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final repo = PrayerRepoImpl(await PrefsStorage.create(), timeZone: () => 'Asia/Riyadh');
    final scheduler = FakeScheduler();
    final cubit = PrayerSettingsCubit(repo, scheduler, PrayerAlerts(repo, scheduler), FakeSounds(), FakeMuezzins());
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(children: [
              TextButton(onPressed: () => MuezzinsSheet.show(context, fajr: false), child: const Text('all')),
              TextButton(onPressed: () => MuezzinsSheet.show(context, fajr: true), child: const Text('fajr')),
            ]),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('all'));
    await tester.pumpAndSettle();
    expect(find.text('المصدر: IslamHouse.com'), findsOneWidget);
    expect(find.text('الحرم المكي · مضمّن في التطبيق'), findsOneWidget);
    expect(find.text('٣٫٤ ميغابايت'), findsOneWidget);
    await tester.tap(find.text('عبد الباسط عبد الصمد'));
    await tester.pumpAndSettle();
    expect(repo.adhan.muezzin().name, 'عبد الباسط عبد الصمد');
    expect(find.text('محمَّل · يعمل دون إنترنت'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tapAt(const Offset(180, 10));
    await tester.pumpAndSettle();
    await tester.tap(find.text('fajr'));
    await tester.pumpAndSettle();
    expect(find.text('نفس المؤذن'), findsOneWidget);
    await tester.tap(find.text('عبد المجيد السريحي'));
    await tester.pumpAndSettle();
    expect(repo.adhan.fajrMuezzinId, '020');
    expect(repo.adhan.muezzin().id, '031');
    expect(tester.takeException(), isNull);
  });
}
