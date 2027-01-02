import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/fasting/data/fasting_repo.dart';
import 'package:quran/features/fasting/domain/fasting_log.dart';
import 'package:quran/features/fasting/view/fasting_cubit.dart';
import 'package:quran/features/fasting/view/fasting_page.dart';
import 'package:quran/features/hijri/view/cubit/hijri_cubit.dart';
import 'package:quran/features/hijri/view/widgets/hijri_day_cell_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2027, 2, 20, 15); // 13 Ramadan 1448
  late FastingRepo repo;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = FastingRepo(await PrefsStorage.create());
  });
  DateTime d(int day) => DateTime(2027, 2, day);

  group('counting', () {
    test('owed is the old days plus the missed ones less those made up', () {
      final log = const FastingLog(older: 3)
          .mark(d(10), FastMark.missed)
          .mark(d(11), FastMark.fasted)
          .mark(d(12), FastMark.qada);
      expect(log.owed, 3);
      expect(log.mark(d(10), null).owed, 2);
    });

    test('a new mark replaces the old one, whatever the time of day', () {
      final log = const FastingLog().mark(DateTime(2027, 2, 10, 23), FastMark.missed).mark(d(10), FastMark.fasted);
      expect(log.marks, hasLength(1));
      expect(log.on(DateTime(2027, 2, 10, 5)), FastMark.fasted);
      expect(log.owed, 0);
    });

    test('never below zero', () {
      expect(const FastingLog(older: 1).mark(d(1), FastMark.qada).withOlder(0).owed, 0);
      expect(const FastingLog().withOlder(-4).older, 0);
    });

    test('saved and read back; damaged data is ignored', () async {
      final log = const FastingLog(older: 30).mark(d(10), FastMark.missed).mark(d(11), FastMark.qada);
      await repo.save(log);
      expect(repo.load(), log);
      expect(FastingLog.fromJson({'older': 'x', 'days': {'2027-02-10': 'what', '2027-02-11': 'qada', 'junk': 'qada'}}).marks,
          hasLength(1));
      expect(FastingLog.fromJson('x'), const FastingLog());
    });
  });

  group('cubit', () {
    test('today can be marked, tomorrow cannot', () async {
      final cubit = FastingCubit(repo, now: () => now);
      await cubit.mark(now, FastMark.fasted);
      expect(cubit.state.on(now), FastMark.fasted);
      expect(cubit.canMark(d(21)), isFalse);
      await cubit.mark(d(21), FastMark.fasted);
      expect(cubit.state.marks, hasLength(1));
      expect(repo.load(), cubit.state);
    });
  });

  group('page', () {
    Future<FastingCubit> open(WidgetTester t, {double width = 320, FastingLog log = const FastingLog()}) async {
      t.view
        ..physicalSize = Size(width, 900)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await repo.save(log);
      final cubit = FastingCubit(repo, now: () => now);
      await t.pumpWidget(MaterialApp(
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: MultiBlocProvider(providers: [
          BlocProvider.value(value: cubit),
          BlocProvider(create: (_) => HijriCubit(now: () => now)),
        ], child: const FastingView()),
      ));
      return cubit;
    }

    Finder day(int hijri) => find.byWidgetPredicate((w) => w is HijriDayCellView && w.cell.day == hijri);

    Finder option(String label) => find.descendant(of: find.byType(BottomSheet), matching: find.text(label));

    testWidgets('marking a missed day raises the count', (t) async {
      final cubit = await open(t);
      expect(find.text('لا قضاء عليك'), findsOneWidget);
      await t.tap(day(10));
      await t.pumpAndSettle();
      await t.tap(option('أفطرت وعليّ قضاء'));
      await t.pumpAndSettle();
      expect(cubit.state.owed, 1);
      expect(find.text('عليك قضاء يوم واحد'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    testWidgets('a made-up day lowers it; none is offered when nothing is owed', (t) async {
      final cubit = await open(t, log: const FastingLog(older: 2));
      expect(find.text('عليك قضاء يومين'), findsOneWidget);
      await t.tap(day(10));
      await t.pumpAndSettle();
      await t.tap(option('صمت قضاءً'));
      await t.pumpAndSettle();
      expect(cubit.state.owed, 1);

      await cubit.setOlder(1);
      await t.tap(day(9));
      await t.pumpAndSettle();
      await t.tap(option('صمت قضاءً'));
      await t.pumpAndSettle();
      expect(cubit.state.on(DateTime(2027, 2, 16)), isNull);
    });

    testWidgets('a mark on today does not melt into its colour', (t) async {
      await open(t, log: const FastingLog().mark(now, FastMark.fasted));
      final today = day(13);
      final icon = t.widget<Icon>(find.descendant(of: today, matching: find.byType(Icon)));
      final cell = t.widget<Material>(find.descendant(of: today, matching: find.byType(Material)));
      expect(icon.color, isNot(cell.color));
    });

    testWidgets('a day to come opens nothing', (t) async {
      await open(t);
      await t.tap(day(20));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('لم يأتِ هذا اليوم بعد'), findsOneWidget);
    });

    testWidgets('old days are typed in, in Arabic digits too', (t) async {
      final cubit = await open(t);
      await t.tap(find.text('أيام سابقة'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '٤٥');
      await t.tap(find.text('حفظ'));
      await t.pumpAndSettle();
      expect(cubit.state.owed, 45);
      expect(find.text('عليك قضاء ٤٥ يومًا'), findsOneWidget);
    });
  });
}
