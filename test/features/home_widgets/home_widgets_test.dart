import 'package:flutter_test/flutter_test.dart';
import 'package:quran/core/routing/app_routes.dart';
import 'package:quran/features/home_widgets/data/home_widget_sync.dart';
import 'package:quran/features/home_widgets/domain/ayah_of_day.dart';
import 'package:quran/features/home_widgets/domain/widget_payloads.dart';
import 'package:quran/features/khatma/domain/khatma_plan.dart';
import 'package:quran/features/prayer/domain/models/calc_settings.dart';
import 'package:quran/features/prayer/domain/models/city.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ayah of the day', () {
    test('every ayah exists, appears once, and is short enough for the widget', () async {
      final repo = QuranRepoImpl(QuranLocalSource());
      expect(AyahOfDay.refs.toSet().length, AyahOfDay.refs.length);
      for (final r in AyahOfDay.refs) {
        final ayah = await repo.getAyah(r.surah, r.ayah);
        expect(ayah, isNotNull, reason: '$r');
        expect(ayah!.plainText.length, lessThanOrEqualTo(110), reason: '$r');
      }
    });

    test('same all day, changes the next day, covers the whole list', () {
      final d = DateTime(2026, 12, 15);
      expect(AyahOfDay.forDate(DateTime(2026, 12, 15, 23, 59)), AyahOfDay.forDate(d));
      expect(AyahOfDay.forDate(d.add(const Duration(days: 1))), isNot(AyahOfDay.forDate(d)));
      final seen = {for (var i = 0; i < AyahOfDay.refs.length; i++) AyahOfDay.forDate(DateTime(2026, 1, 1 + i))};
      expect(seen.length, AyahOfDay.refs.length);
    });
  });

  group('payloads', () {
    final cairo = City.all.first.location;

    test('prayer: 7 days of 6 times, in order, Friday noon named', () {
      final now = DateTime(2026, 12, 15, 9);
      final data = WidgetPayloads.prayer(now, cairo, const CalcSettings());
      final items = data['items'] as List<Map<String, Object>>;
      expect(data['city'], cairo.name);
      expect(items.length, 7 * 6);
      final at = [for (final i in items) i['at'] as int];
      expect(at, [...at]..sort());
      // 18 Dec 2026 is a Friday (day 3).
      expect(items.where((i) => i['day'] == 3).map((i) => i['name']), contains('الجمعة'));
      expect(items.first['time'], contains('ص'));
    });

    test('wird: invitation, today\'s pages, finished', () {
      expect(WidgetPayloads.wird(null, (_) => '')['line'], 'ابدأ ختمة');
      final plan = KhatmaPlan(days: 30, start: DateTime(2026, 12, 1), done: const {1, 2});
      final w = WidgetPayloads.wird(plan, (p) => 'سورة $p');
      expect(w['line'], 'صفحة ٤١–٦٠');
      expect(w['sub'], contains('سورة 41'));
      expect(w['progress'], 7);
      final done = KhatmaPlan(days: 2, start: DateTime(2026, 12, 1), done: const {1, 2});
      expect(WidgetPayloads.wird(done, (_) => '')['progress'], 100);
    });
  });

  test('widget links round-trip to routes, other links are ignored', () {
    for (final r in [AppRoutes.prayer, AppRoutes.khatma, AppRoutes.read(13, ayah: 28)]) {
      expect(HomeWidgetSync.routeOf(HomeWidgetSync.link(r)), r);
    }
    expect(HomeWidgetSync.routeOf(Uri.parse('https://example.com/?to=/prayer')), isNull);
    expect(HomeWidgetSync.routeOf(Uri.parse('quranapp://open?to=https://evil.com')), isNull);
    expect(HomeWidgetSync.routeOf(Uri.parse('quranapp://open?to=//evil.com')), isNull);
    expect(HomeWidgetSync.routeOf(null), isNull);
  });
}
