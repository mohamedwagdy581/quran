import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/features/hijri/view/cubit/hijri_cubit.dart';
import 'package:quran/features/hijri/view/pages/hijri_page.dart';
import 'package:quran/features/hijri/view/widgets/hijri_day_cell_view.dart';

void main() {
  testWidgets('shows the month, occasions and navigates months', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final cubit = HijriCubit(now: () => DateTime(2026, 12, 15));
    addTearDown(cubit.close);

    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: BlocProvider.value(value: cubit, child: const HijriView()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('النهارده ٦ رجب ١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('رجب ١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('ديسمبر ٢٠٢٦ · يناير ٢٠٢٧'), findsOneWidget);
    expect(find.text('سبت'), findsOneWidget);
    expect(find.text('المناسبات الجاية'), findsOneWidget);

    // Tap a day -> snackbar with its Gregorian date.
    await tester.tap(find.byWidgetPredicate((w) => w is HijriDayCellView && w.cell.day == 13));
    await tester.pump();
    expect(find.text('١٣ رجب = التلات ٢٢ ديسمبر ٢٠٢٦'), findsOneWidget);

    await tester.tap(find.byTooltip('الشهر الجاي'));
    await tester.pumpAndSettle();
    expect(find.text('شعبان ١٤٤٨ هـ'), findsOneWidget);
    expect(find.text('ارجع للشهر الحالي'), findsOneWidget);

    await tester.tap(find.text('ارجع للشهر الحالي'));
    await tester.pumpAndSettle();
    expect(find.text('رجب ١٤٤٨ هـ'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('تذكير صيام الاتنين والخميس'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('أول رمضان'), findsOneWidget);
    expect(find.text('باقي ٥٥ يوم'), findsOneWidget);
    expect(find.text('الإسراء والمعراج'), findsNothing);
  });
}
