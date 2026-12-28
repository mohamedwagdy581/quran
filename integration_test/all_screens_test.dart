import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/app/my_app.dart';
import 'package:quran/core/di/app_di.dart';
import 'package:quran/core/routing/app_router.dart';
import 'package:quran/core/routing/app_routes.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/features/seasonal/domain/fasting_planner.dart';
import 'package:quran/features/seasonal/domain/ramadan_planner.dart';
import 'package:quran/features/seasonal/domain/seasonal_settings.dart';
import 'package:quran/features/translation/domain/translation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Opens every screen in light and dark, every page style, and checks the
/// online texts and the reminder schedule. Saved settings are put back at the
/// end, so it can run on a phone in use (`flutter run --profile -t`).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every screen', (t) async {
    final problems = <String>[];
    var where = 'start';
    final old = FlutterError.onError;
    FlutterError.onError = (d) => problems.add('$where: ${d.exceptionAsString().split('\n').first}');

    Future<void> pump(int ms) async {
      for (var i = 0; i < ms ~/ 50; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> check(String name, Future<void> Function() body) async {
      where = name;
      final before = problems.length;
      try {
        await body();
      } catch (e) {
        problems.add('$name: ${'$e'.split('\n').first}');
      }
      debugPrint('CHECK ${problems.length == before ? 'ok  ' : 'FAIL'} $name');
    }

    await JustAudioBackground.init(androidNotificationChannelId: 'test.audio', androidNotificationChannelName: 'test');
    await AppDI.init();
    final prefs = await SharedPreferences.getInstance();
    final saved = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    try {
      await t.pumpWidget(const MyApp());
      await pump(4000);
      final settings = AppDI.settingsCubit;

      const routes = [
        AppRoutes.quran, AppRoutes.quranSearch, AppRoutes.quranBookmarks, AppRoutes.downloads, AppRoutes.khatma, //
        AppRoutes.azkar, '/azkar/list', '/azkar/category/morning', '/azkar/section/situational', '/azkar/section/prophetic', '/azkar/section/prayer', '/azkar/quran-duas', '/azkar/ruqyah', '/azkar/names', '/azkar/mobasharon', '/azkar/mobasharon/0', AppRoutes.sebha, //
        AppRoutes.prayer, AppRoutes.prayerSettings, AppRoutes.prayerLocation, AppRoutes.qibla, AppRoutes.mosques,
        AppRoutes.hijri, AppRoutes.dateConverter, AppRoutes.ramadan, AppRoutes.zakat, //
        AppRoutes.settings, AppRoutes.seasonalAlerts, AppRoutes.guide,
      ];
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await settings.setThemeMode(mode);
        for (final r in routes) {
          await check('${mode.name} $r', () async {
            appRouter.go(r);
            await pump(900);
            expect(find.byType(Scaffold), findsWidgets);
            expect(find.textContaining('Page Not Found'), findsNothing);
            // Scroll to the end, so rows below the fold are built too.
            final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
            if (lists.evaluate().isNotEmpty) {
              await t.fling(lists.last, const Offset(0, -900), 3000, warnIfMissed: false);
              await pump(500);
            }
          });
        }
      }

      for (final style in MushafStyle.values) {
        for (final page in [1, 2, 50, 300, 604]) {
          await check('mushaf ${style.name} page $page', () async {
            await settings.setReadingMode(ReadingMode.mushaf);
            await settings.setMushafStyle(style);
            appRouter.go(AppRoutes.quran);
            await pump(200);
            appRouter.go(AppRoutes.readPage(page));
            await pump(1200);
            expect(find.byTooltip('شكل الصفحة'), findsOneWidget);
          });
        }
      }
      await check('mushaf text enlarged', () async {
        await settings.setMushafZoom(1.6);
        await pump(500);
        await settings.setMushafZoom(1);
      });
      await check('verses with a translation', () async {
        await settings.setReadingMode(ReadingMode.verses);
        await settings.setTranslation(Translation.english);
        appRouter.go(AppRoutes.quran);
        await pump(200);
        appRouter.go(AppRoutes.read(112));
        await pump(4000);
        expect(find.textContaining('Allah', findRichText: true), findsWidgets);
      });

      for (final tr in Translation.values) {
        await check('translation ${tr.name}', () async {
          expect((await AppDI.translationRepo.surah(tr, 108)).length, 3);
        });
      }
      await check('tafsir', () async => expect((await AppDI.tafsirRepo.surah(108)).length, 3));

      await check('recitation plays and moves on', () async {
        final player = AppDI.recitationCubit;
        await player.playSurah(108);
        for (var i = 0; i < 400 && !(player.state.playing && player.state.current?.ayah == 2); i++) {
          await pump(100);
        }
        expect(player.state.current?.ayah, 2);
        await player.stop();
      });

      await check('reminders reach the system', () async {
        await AppDI.seasonalRepo.save(SeasonalSettings(
          fasting: FastingKind.values.toSet(),
          ramadan: const RamadanAlertSettings(suhoorBefore: 60, iftarBefore: 15, taraweehAfter: 10, lastTen: true),
        ));
        await AppDI.prayerAlerts.refresh();
        final pending = await AppDI.notifications.plugin.pendingNotificationRequests();
        final seasonal = pending.where((p) => p.id >= 300 && p.id < 400).length;
        debugPrint('CHECK pending: ${pending.length}, seasonal: $seasonal');
        expect(seasonal, greaterThan(0));
        if (defaultTargetPlatform == TargetPlatform.iOS) expect(pending.length, lessThanOrEqualTo(64));
      });
    } finally {
      await pump(500);
      for (final k in prefs.getKeys().difference(saved.keys.toSet())) {
        await prefs.remove(k);
      }
      for (final MapEntry(:key, :value) in saved.entries) {
        await switch (value) {
          final bool v => prefs.setBool(key, v),
          final int v => prefs.setInt(key, v),
          final double v => prefs.setDouble(key, v),
          final String v => prefs.setString(key, v),
          final List<Object?> v => prefs.setStringList(key, v.cast<String>()),
          _ => Future.value(true),
        };
      }
      await AppDI.prayerAlerts.refresh();
      FlutterError.onError = old;
    }
    final same = {for (final k in prefs.getKeys()) k: prefs.get(k)};
    debugPrint('CHECK settings put back: ${mapEquals(same, saved)}');
    debugPrint('CHECK DONE, problems: ${problems.length}\n${problems.join('\n')}');
    expect(problems, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 6)));
}
