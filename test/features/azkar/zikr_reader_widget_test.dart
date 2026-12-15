import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/features/azkar/view/cubit/zikr_reader_cubit.dart';
import 'package:quran/features/azkar/view/sections/zikr_reader_section.dart';

import 'azkar_test_utils.dart';

void main() {
  testWidgets('tapping a zikr counts down, finishes and shows the snackbar', (
    tester,
  ) async {
    final storage = await mockStorage();
    final repo = await fakeRepo(
      TestClock(DateTime(2026, 12, 14)),
      storage: storage,
    );
    final cubit = ZikrReaderCubit(repo, 'evening');
    await tester.runAsync(cubit.load);

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => AppSettingsCubit(storage)),
              BlocProvider.value(value: cubit),
            ],
            child: const Scaffold(body: ZikrReaderSection()),
          ),
        ),
      ),
    );

    expect(find.text('الله أكبر'), findsOneWidget);
    expect(find.text('١ / ١'), findsOneWidget);
    expect(find.text('٠ / ١'), findsOneWidget); // progress bar

    await tester.tap(find.text('الله أكبر'));
    await tester.pump();

    expect(find.text('تم ✓'), findsOneWidget);
    expect(find.text('١ / ١'), findsOneWidget); // progress bar now full
    expect(find.text('تقبّل الله منك ✓'), findsOneWidget);

    await tester.tap(find.text('إعادة'));
    await tester.pump();
    expect(find.text('تم ✓'), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
