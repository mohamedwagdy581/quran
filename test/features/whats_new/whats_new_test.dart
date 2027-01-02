import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/routing/app_router.dart';
import 'package:quran/core/routing/app_routes.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/whats_new/introduction.dart';
import 'package:quran/features/whats_new/release.dart';
import 'package:quran/features/whats_new/whats_new_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<Introduction> launch() async => Introduction(await PrefsStorage.create());

  test('the version being built says what it adds', () {
    final version = RegExp(r'^version: ([\d.]+)\+', multiLine: true)
        .firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(Release.latest.version, version, reason: 'add a Release for $version to release.dart');
    expect(Release.latest.items, isNotEmpty);
  });

  test('every "try it" opens a page that exists', () {
    for (final route in [AppRoutes.welcome, AppRoutes.whatsNew, for (final r in Release.all) for (final i in r.items) ?i.route]) {
      expect(appRouter.configuration.findMatch(Uri.parse(route)).isError, isFalse, reason: route);
    }
  });

  test('a first run opens the guide once, and not the additions after it', () async {
    SharedPreferences.setMockInitialValues({});
    final first = await launch();
    await (await PrefsStorage.create()).setBool('something', true);
    expect(await first.next(), AppRoutes.welcome);
    expect(await first.next(), isNull);
    expect(await (await launch()).next(), isNull);
  });

  test('an update opens the additions once', () async {
    SharedPreferences.setMockInitialValues({'settings.keep_awake': true});
    expect(await (await launch()).next(), AppRoutes.whatsNew);
    expect(await (await launch()).next(), isNull);
  });

  for (final (width, text) in [(320.0, 2.0), (900.0, 1.0)]) {
    testWidgets('the page reads at $width, text x$text', (t) async {
      t.view
        ..physicalSize = Size(width, 640)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(text)),
          child: Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
        home: const WhatsNewPage(),
      ));
      for (final n in Release.latest.items) {
        await t.scrollUntilVisible(find.text(n.title), 200, scrollable: find.byType(Scrollable).first);
      }
      expect(t.takeException(), isNull);
    });
  }
}
