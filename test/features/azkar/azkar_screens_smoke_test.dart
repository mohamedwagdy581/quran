import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/azkar/data/repos/azkar_repo_impl.dart';
import 'package:quran/features/azkar/domain/models/asmaa_allah.dart';
import 'package:quran/features/azkar/domain/models/azkar_collection.dart';
import 'package:quran/features/azkar/domain/models/mobashar.dart';
import 'package:quran/features/azkar/domain/models/quran_dua.dart';
import 'package:quran/features/azkar/domain/models/ruqyah.dart';
import 'package:quran/features/azkar/domain/models/sadaka.dart';
import 'package:quran/features/azkar/view/cubit/azkar_content_cubit.dart';
import 'package:quran/features/azkar/view/cubit/azkar_home_cubit.dart';
import 'package:quran/features/azkar/view/cubit/chapter_list_cubit.dart';
import 'package:quran/features/azkar/view/sections/asmaa_allah_section.dart';
import 'package:quran/features/azkar/view/sections/azkar_tiles_section.dart';
import 'package:quran/features/azkar/view/sections/chapter_list_section.dart';
import 'package:quran/features/azkar/view/sections/mobashar_detail_section.dart';
import 'package:quran/features/azkar/view/sections/mobasharon_section.dart';
import 'package:quran/features/azkar/view/sections/quran_duas_section.dart';
import 'package:quran/features/azkar/view/sections/reminder_row_section.dart';
import 'package:quran/features/azkar/view/sections/ruqyah_section.dart';
import 'package:quran/features/azkar/view/sections/sadaka_section.dart';
import 'package:quran/features/azkar/view/sections/today_progress_section.dart';
import 'package:quran/features/azkar/view/sections/zikr_of_day_section.dart';

import 'azkar_test_utils.dart';

/// Renders every azkar screen with the real bundled data (no overflow/errors).
void main() {
  late PrefsStorage storage;
  late AzkarRepoImpl repo;

  setUp(() async {
    storage = await mockStorage();
    repo = AzkarRepoImpl(storage, now: () => DateTime(2026, 12, 14));
  });

  Future<void> pump<C extends BlocBase<Object?>>(WidgetTester tester, C cubit, Widget body) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => AppSettingsCubit(storage)),
              BlocProvider<C>.value(value: cubit),
            ],
            child: Scaffold(body: body),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  Future<AzkarContentCubit<T>> loaded<T>(WidgetTester tester, Future<T> Function() f) async {
    final cubit = AzkarContentCubit<T>(f);
    await tester.runAsync(cubit.load);
    return cubit;
  }

  testWidgets('home sections', (tester) async {
    final cubit = AzkarHomeCubit(repo);
    await tester.runAsync(cubit.load);
    await pump(
      tester,
      cubit,
      ListView(
        children: const [
          TodayProgressSection(),
          ZikrOfDaySection(),
          AzkarTilesSection(),
          ReminderRowSection(),
        ],
      ),
    );
    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('ذكر اليوم'), findsOneWidget);
    expect(find.text('٦ أقسام'), findsOneWidget);
  });

  testWidgets('situational list with search', (tester) async {
    final cubit = ChapterListCubit(repo, AzkarCollection.situational);
    await tester.runAsync(cubit.load);
    await pump(tester, cubit, const ChapterListSection());
    await tester.enterText(find.byType(TextField), 'السفر');
    await tester.pump();
    expect(find.text('دعاء السفر'), findsOneWidget);
  });

  testWidgets('quran duas', (tester) async {
    await pump(
      tester,
      await loaded<List<QuranDua>>(tester, repo.getQuranDuas),
      const QuranDuasSection(),
    );
    expect(find.textContaining('سورة البَقَرَة'), findsWidgets);
  });

  testWidgets('ruqyah', (tester) async {
    await pump(tester, await loaded<Ruqyah>(tester, repo.getRuqyah), const RuqyahSection());
  });

  testWidgets('names of Allah', (tester) async {
    await pump(
      tester,
      await loaded<AsmaaAllah>(tester, repo.getAsmaaAllah),
      const AsmaaAllahSection(),
    );
  });

  testWidgets('mobasharon list and detail', (tester) async {
    final cubit = await loaded<List<Mobashar>>(tester, repo.getMobasharon);
    await pump(tester, cubit, const MobasharonSection());
    await pump(tester, cubit, const MobasharDetailSection(index: 0));
    expect(find.textContaining('مكان الدفن'), findsOneWidget);
  });

  testWidgets('sadaka', (tester) async {
    await pump(tester, await loaded<Sadaka>(tester, repo.getSadaka), const SadakaSection());
    expect(find.text('صدقة جارية على روح'), findsOneWidget);
  });
}
