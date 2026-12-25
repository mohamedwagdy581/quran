import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/core/settings/app_settings_cubit.dart';
import 'package:quran/core/settings/app_settings_state.dart';
import 'package:quran/core/storage/prefs_storage.dart';
import 'package:quran/core/ui/app_theme.dart';
import 'package:quran/features/quran/data/datasources/quran_local_source.dart';
import 'package:quran/features/quran/data/repos/quran_repo_impl.dart';
import 'package:quran/features/quran/data/repos/reading_progress_repo_impl.dart';
import 'package:quran/features/quran/view/cubit/reader_cubit.dart';
import 'package:quran/features/quran/view/sections/reader_app_bar.dart';
import 'package:quran/features/quran/view/widgets/mushaf_style_picker.dart';
import 'package:quran/features/settings/view/sections/mushaf_style_section.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PrefsStorage storage;
  late AppSettingsCubit cubit;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    storage = await PrefsStorage.create();
    cubit = AppSettingsCubit(storage);
  });

  Widget app(Widget child, {ReaderCubit? reader}) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: cubit),
          if (reader != null) BlocProvider.value(value: reader),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: Directionality(textDirection: TextDirection.rtl, child: child)),
      );

  testWidgets('picker offers the two styles and applies a tap', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(app(const Scaffold(body: MushafStylePicker())));
    expect(find.text('وارِف'), findsOneWidget);
    expect(find.text('مزخرف'), findsOneWidget);
    expect(find.textContaining('التجويد'), findsNothing);

    await t.tap(find.text('مزخرف'));
    await t.pump();
    expect(cubit.state.mushafStyle, MushafStyle.ornamented);
    expect(
      t.getSemantics(find.bySemanticsLabel(RegExp('مزخرف'))),
      isSemantics(isSelected: true, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('settings card explains when the chosen style shows', (t) async {
    await t.pumpWidget(app(const Scaffold(body: SingleChildScrollView(child: MushafStyleSection()))));
    expect(find.text('هيظهر لما تختار «صفحات المصحف».'), findsOneWidget);
    await cubit.setReadingMode(ReadingMode.mushaf);
    await t.pump();
    expect(find.text('الشكل الأساسي، والخط بالمقاس اللي تختاره.'), findsOneWidget);
    await cubit.setMushafStyle(MushafStyle.ornamented);
    await t.pump();
    expect(find.text('الخط بيتظبط لوحده عشان الصفحة كلها تبان جوه الإطار.'), findsOneWidget);
  });

  testWidgets('reader bar: palette in mushaf mode only, no size buttons when ornamented', (t) async {
    t.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final reader = ReaderCubit(QuranRepoImpl(QuranLocalSource()), ReadingProgressRepoImpl(storage));
    await t.runAsync(() => reader.load(2));
    await t.pumpWidget(app(const Scaffold(appBar: ReaderAppBar()), reader: reader));
    expect(find.byTooltip('شكل الصفحة'), findsNothing);
    expect(find.byTooltip('تكبير الخط'), findsOneWidget);

    Color colorOf(String label) =>
        t.widget<RichText>(find.descendant(of: find.text(label), matching: find.byType(RichText))).text.style!.color!;
    expect(colorOf('أ+'), AppTheme.light().appBarTheme.foregroundColor);

    await cubit.setReadingMode(ReadingMode.mushaf);
    await t.pump();
    expect(find.byTooltip('تكبير الخط'), findsOneWidget);
    await t.pumpAndSettle();
    expect(colorOf('أ+'), AppTheme.light().appBarTheme.foregroundColor);
    await t.tap(find.byTooltip('شكل الصفحة'));
    await t.pumpAndSettle();
    await t.tap(find.text('مزخرف'));
    await t.pumpAndSettle();
    expect(cubit.state.mushafStyle, MushafStyle.ornamented);
    expect(find.byTooltip('تكبير الخط'), findsNothing);
    expect(find.byTooltip('تصغير الخط'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
