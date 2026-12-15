import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/utils/arabic_text.dart';
import '../../khatma/data/khatma_repo.dart';
import '../../prayer/domain/repos/prayer_repo.dart';
import '../../quran/domain/repos/quran_repo.dart';
import '../domain/ayah_of_day.dart';
import '../domain/widget_payloads.dart';
import '../view/ayah_widget_image.dart';

/// Pushes fresh data to the three home-screen widgets (next prayer, wird,
/// ayah of the day). Call [refresh] on launch and when the app goes to the
/// background; it never throws.
class HomeWidgetSync {
  HomeWidgetSync(this._prayer, this._khatma, this._quran, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final PrayerRepo _prayer;
  final KhatmaRepo _khatma;
  final QuranRepo _quran;
  final DateTime Function() _now;

  /// iOS App Group shared with the widget extension.
  static const appGroup = 'group.com.mohamedwagdy4153.quran';

  static const prayerWidget = 'NextPrayerWidget';
  static const wirdWidget = 'WirdWidget';
  static const ayahWidget = 'AyahWidget';
  static const _androidPackage = 'com.mohamedwagdy4153.quran.widgets';

  /// Size of the rendered ayah picture (a 4x2 widget).
  static const ayahSize = Size(340, 160);

  /// Ayah pictures rendered ahead, so the widget changes daily while the
  /// app stays closed.
  static const ayahDays = 3;

  /// Link a widget tap opens: `quranapp://open?to=/prayer&homeWidget`.
  static Uri link(String route) => Uri(scheme: 'quranapp', host: 'open', query: 'to=${Uri.encodeComponent(route)}&homeWidget');

  /// Route inside a widget link, or null when [uri] isn't one.
  static String? routeOf(Uri? uri) {
    if (uri == null || uri.scheme != 'quranapp') return null;
    final to = uri.queryParameters['to'];
    return to != null && to.startsWith('/') && !to.startsWith('//') ? to : null;
  }

  bool _busy = false;

  Future<void> refresh() async {
    if (_busy || !(Platform.isAndroid || Platform.isIOS)) return;
    _busy = true;
    try {
      await HomeWidget.setAppGroupId(appGroup);
      // One failing widget must not stop the others.
      for (final step in [_syncPrayer, _syncWird, _syncAyah]) {
        try {
          await step();
        } catch (e) {
          debugPrint('HomeWidgetSync: $e');
        }
      }
    } catch (e) {
      debugPrint('HomeWidgetSync: $e');
    } finally {
      _busy = false;
    }
  }

  Future<void> _syncPrayer() async {
    final loc = _prayer.location;
    final now = _now();
    final data = loc == null ? null : WidgetPayloads.prayer(now, loc, _prayer.calc);
    await HomeWidget.saveWidgetData<String>('prayer', data == null ? null : jsonEncode(data));
    await HomeWidget.saveWidgetData<String>('prayer.link', link(loc == null ? AppRoutes.prayerLocation : AppRoutes.prayer).toString());
    await _update(prayerWidget);
    if (Platform.isAndroid && data != null) {
      // Redraw right after each prayer so "next" moves on.
      final times = [
        for (final i in data['items'] as List<Map<String, Object>>)
          if ((i['at'] as int) > now.millisecondsSinceEpoch)
            DateTime.fromMillisecondsSinceEpoch(i['at'] as int).add(const Duration(seconds: 5)),
      ];
      await HomeWidget.scheduleWidgetUpdates(times, qualifiedAndroidName: '$_androidPackage.$prayerWidget');
    }
  }

  Future<void> _syncWird() async {
    final plan = _khatma.load();
    final names = <int, String>{};
    if (plan != null && !plan.finished) {
      final page = plan.pagesOf(plan.nextDay).from;
      final ayahs = await _quran.getPageAyahs(page);
      if (ayahs.isNotEmpty) names[page] = 'سورة ${(await _quran.getSurah(ayahs.first.surahNumber)).nameAr}';
    }
    final data = WidgetPayloads.wird(plan, (p) => names[p] ?? 'صفحة ${ArabicText.digits(p)}');
    await HomeWidget.saveWidgetData<String>('wird', jsonEncode(data));
    await HomeWidget.saveWidgetData<String>('wird.link', link(AppRoutes.khatma).toString());
    await _update(wirdWidget);
  }

  /// Renders today's and the next days' ayah pictures once per day.
  Future<void> _syncAyah() async {
    final today = _dayKey(_now());
    if (await HomeWidget.getWidgetData<String>('ayah.synced') == today) return;
    final keys = <String>[];
    for (var i = 0; i < ayahDays; i++) {
      final d = _now();
      final day = DateTime(d.year, d.month, d.day + i);
      final key = _dayKey(day);
      final ref = AyahOfDay.forDate(day);
      final ayah = await _quran.getAyah(ref.surah, ref.ayah);
      if (ayah == null) continue;
      final surah = await _quran.getSurah(ref.surah);
      await HomeWidget.renderFlutterWidget(
        AyahWidgetImage(
          text: ayah.text,
          reference: 'سورة ${surah.nameAr} · آية ${ArabicText.digits(ref.ayah)}',
          size: ayahSize,
        ),
        key: 'ayah.img.$key',
        logicalSize: ayahSize,
        pixelRatio: 3,
      );
      await HomeWidget.saveWidgetData<String>('ayah.link.$key', link(AppRoutes.read(ref.surah, ayah: ref.ayah)).toString());
      keys.add(key);
    }
    // The widget shows the newest day not after today.
    await HomeWidget.saveWidgetData<String>('ayah.days', keys.join(','));
    await HomeWidget.saveWidgetData<String>('ayah.synced', today);
    await _update(ayahWidget);
  }

  Future<void> _update(String name) =>
      HomeWidget.updateWidget(iOSName: name, qualifiedAndroidName: '$_androidPackage.$name');

  /// "20261215" — sorts like the date.
  static String _dayKey(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
}
