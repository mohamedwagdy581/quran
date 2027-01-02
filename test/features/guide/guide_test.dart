import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/guide/domain/guide_step.dart';
import 'package:quran/features/guide/view/guide_invite.dart';
import 'package:quran/features/guide/view/guide_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppSettingsCubit settings;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = AppSettingsCubit(await PrefsStorage.create());
  });

  Widget app(Widget home, {double text = 1}) => BlocProvider.value(
        value: settings,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
            child: Directionality(textDirection: TextDirection.rtl, child: child!),
          ),
          home: home,
        ),
      );

  test('every step has its picture', () {
    for (final s in GuideStep.all) {
      expect(File(s.asset).existsSync(), isTrue, reason: s.asset);
    }
  });

  for (final (width, text) in [(320.0, 1.0), (375.0, 1.6), (900.0, 1.0)]) {
    testWidgets('all steps can be read at $width, text x$text', (t) async {
      t.view
        ..physicalSize = Size(width, 640)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(app(const GuidePage(), text: text));
      for (final s in GuideStep.all) {
        expect(find.text(s.title), findsOneWidget);
        if (s != GuideStep.all.last) {
          await t.tap(find.text('التالي'));
          await t.pumpAndSettle();
        }
      }
      expect(find.text('تم'), findsOneWidget);
      await t.tap(find.text('السابق'));
      await t.pumpAndSettle();
      expect(find.text('التالي'), findsOneWidget);
    });
  }

  testWidgets('the invitation stays away once closed', (t) async {
    await t.pumpWidget(app(const Scaffold(body: GuideInvite())));
    expect(find.text('أول مرة مع وارِف؟'), findsOneWidget);
    await t.tap(find.byTooltip('إخفاء'));
    await t.pump();
    expect(find.text('أول مرة مع وارِف؟'), findsNothing);
    expect(AppSettingsCubit(await PrefsStorage.create()).state.guideSeen, isTrue);
  });

  testWidgets('opening the guide counts as seen', (t) async {
    await t.pumpWidget(app(const GuidePage()));
    expect(settings.state.guideSeen, isTrue);
  });

  testWidgets('the first run greets the user and can be skipped', (t) async {
    await t.pumpWidget(app(Builder(
      builder: (context) => TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const GuidePage(welcome: true))),
        child: const Text('open'),
      ),
    )));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('أهلًا بك في وارِف'), findsOneWidget);
    await t.tap(find.text('تخطٍّ'));
    await t.pumpAndSettle();
    expect(find.byType(GuidePage), findsNothing);
  });
}
