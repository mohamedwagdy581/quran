import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/view/cubit/search_cubit.dart';
import 'package:quran/features/quran/view/pages/search_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final quran = QuranRepoImpl(QuranLocalSource());

  Future<SearchCubit> searched(String query) async {
    final cubit = SearchCubit(quran, debounce: Duration.zero);
    await _query(cubit, query);
    return cubit;
  }

  test('groups count the matches of each surah, in mushaf order', () async {
    final s = (await searched('موسي')).state;
    expect(s.groups.fold(0, (n, g) => n + g.count), s.ayahs.length);
    expect(s.groups.map((g) => g.number), orderedEquals([...s.groups.map((g) => g.number)]..sort()));
    expect(s.groups.first.label, s.ayahs.first.surahName);
  });

  test('choosing a surah narrows the results, choosing it again clears', () async {
    final cubit = await searched('موسي');
    final baqarah = cubit.state.groups.firstWhere((g) => g.number == 2);
    cubit.choose(2);
    expect(cubit.state.visible, hasLength(baqarah.count));
    expect(cubit.state.visible.every((m) => m.ayah.surahNumber == 2), isTrue);
    cubit.choose(2);
    expect(cubit.state.visible, cubit.state.ayahs);
  });

  test('by juz: counts and choice follow the juz', () async {
    final cubit = await searched('موسي');
    cubit
      ..choose(2)
      ..groupBy(SearchBy.juz);
    expect(cubit.state.group, isNull, reason: 'surah 2 is not juz 2');
    final first = cubit.state.groups.first;
    cubit.choose(first.number);
    expect(cubit.state.visible, hasLength(first.count));
    expect(cubit.state.visible.every((m) => m.ayah.juz == first.number), isTrue);
  });

  test('a new query keeps the choice only while it has results there', () async {
    final cubit = await searched('موسي');
    cubit.choose(2);
    await _query(cubit, 'فرعون');
    expect(cubit.state.group, 2);
    await _query(cubit, 'برب الفلق');
    expect(cubit.state.group, isNull);
    expect(cubit.state.visible, hasLength(1));
  });

  testWidgets('the page shows counts and filters on tap', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = (await tester.runAsync(() => searched('برب')))!;
    final all = cubit.state.ayahs.length;
    await tester.pumpWidget(MaterialApp(
      home: Directionality(textDirection: TextDirection.rtl, child: SearchPage(cubit: cubit)),
    ));
    final g = cubit.state.groups.first;
    final chip = find.byKey(ValueKey('group-${g.number}'));
    expect(chip, findsOneWidget);
    await tester.tap(chip);
    await tester.pump();
    expect(cubit.state.visible.length, lessThan(all));
    expect(tester.takeException(), isNull);
  });
}

Future<void> _query(SearchCubit cubit, String query) async {
  cubit.onQuery(query);
  await cubit.stream.firstWhere((s) => !s.searching);
}
