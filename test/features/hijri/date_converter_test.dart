import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/features/hijri/domain/hijri_date_service.dart';
import 'package:quran/features/hijri/view/cubit/date_converter_cubit.dart';
import 'package:quran/features/hijri/view/pages/date_converter_page.dart';

void main() {
  DateConverterCubit make() => DateConverterCubit(now: () => DateTime(2026, 12, 28));

  test('starts today and converts both ways', () {
    final c = make();
    expect(c.state.toHijri, isTrue);
    expect(c.state.hijri, const HijriDate(year: 1448, month: 7, day: 19));
    c.setGregorian(DateTime(2027, 2, 8));
    expect(c.state.hijri, const HijriDate(year: 1448, month: 9, day: 1));
    c.setHijri(1448, 10, 1);
    expect(c.state.gregorian, DateTime(2027, 3, 9));
  });

  test('day 30 becomes 29 in a short month', () {
    final c = make()..setHijri(1448, 9, 30);
    expect(c.state.hijri, const HijriDate(year: 1448, month: 9, day: 29));
    expect(c.state.gregorian, DateTime(2027, 3, 8));
  });

  test('both ends of the range work', () {
    final c = make()..setHijri(HijriDateService.minYear, 1, 1);
    expect(c.state.gregorian, DateConverterCubit.firstDay);
    c.setGregorian(DateConverterCubit.firstDay);
    expect(c.state.hijri, const HijriDate(year: HijriDateService.minYear, month: 1, day: 1));
    c.setHijri(HijriDateService.maxYear, 12, 30);
    expect(c.state.gregorian, DateConverterCubit.lastDay);
    c.setGregorian(DateConverterCubit.lastDay);
    expect((c.state.hijri.year, c.state.hijri.month), (HijriDateService.maxYear, 12));
  });

  for (final (width, scale) in [(390.0, 1.0), (320.0, 2.0)]) {
    testWidgets('page: result with weekday, both directions ($width, x$scale)', (tester) async {
      tester.view.physicalSize = Size(width, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = make()..setGregorian(DateTime(2027, 2, 8));
      addTearDown(cubit.close);
      await tester.pumpWidget(MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(textDirection: TextDirection.rtl, child: child!),
        ),
        home: BlocProvider.value(value: cubit, child: const DateConverterView()),
      ));
      expect(find.text('الاثنين ١ رمضان ١٤٤٨ هـ'), findsOneWidget);
      expect(find.textContaining('قد يختلف يومًا حسب رؤية الهلال'), findsOneWidget);
      await tester.tap(find.text('هجري إلى ميلادي'));
      await tester.pumpAndSettle();
      expect(find.text('الاثنين ٨ فبراير ٢٠٢٧'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
