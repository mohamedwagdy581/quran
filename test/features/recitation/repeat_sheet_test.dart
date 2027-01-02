import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/recitation/data/repos/recitation_repo_impl.dart';
import 'package:quran/features/recitation/view/cubit/recitation_cubit.dart';
import 'package:quran/features/recitation/view/cubit/recitation_state.dart';
import 'package:quran/features/recitation/view/widgets/player_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recitation_test.dart' show FakePlayer;

void main() {
  testWidgets('repeat sheet sets the count, endless and auto-next', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 720)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final storage = await PrefsStorage.create();
    final cubit = RecitationCubit(
      RecitationRepoImpl(storage, rootDir: () => throw UnimplementedError()),
      QuranRepoImpl(QuranLocalSource()),
      FakePlayer(),
    );
    addTearDown(cubit.close);
    await tester.runAsync(() => cubit.playSurah(112));

    await tester.pumpWidget(BlocProvider.value(
      value: cubit,
      child: MaterialApp(
        builder: (_, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const Scaffold(bottomNavigationBar: PlayerBar()),
      ),
    ));
    await tester.tap(find.byTooltip('التكرار والتشغيل'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('مرة واحدة'), findsOneWidget);

    await tester.tap(find.byTooltip('زيادة مرة'));
    await tester.pump();
    expect(cubit.state.surahRepeat, 2);
    expect(find.text('مرتين'), findsOneWidget);
    expect(find.textContaining('١ من ٢'), findsOneWidget); // player bar

    expect(find.text('تكرار كل السور بالعدد نفسه'), findsNothing);
    await tester.tap(find.text('متابعة السورة التالية'));
    await tester.pump();
    expect(cubit.state.autoNext, isTrue);
    expect(cubit.state.repeatEach, isFalse);

    await tester.tap(find.text('تكرار كل السور بالعدد نفسه'));
    await tester.pump();
    expect(cubit.state.repeatEach, isTrue);
    expect(find.text('تُشغَّل كل سورة مرتين'), findsOneWidget);

    await tester.tap(find.text('تكرار السورة دون توقف'));
    await tester.pump();
    expect(cubit.state.surahRepeat, RecitationState.endless);
    expect(tester.takeException(), isNull);
  });
}
