import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran/features/zakat/view/cubit/zakat_cubit.dart';
import 'package:quran/features/zakat/view/pages/zakat_page.dart';

void main() {
  testWidgets('typing amounts updates the result card live', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final cubit = ZakatCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
      home: BlocProvider.value(value: cubit, child: const ZakatView()),
    ));
    await tester.pumpAndSettle();

    expect(find.text('اكتب سعر جرام الدهب عشان نحسب النصاب'), findsOneWidget);
    expect(find.text('سعر جرام الفضة النهارده'), findsNothing);

    Finder field(String label) => find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first,
          matching: find.byType(TextField),
        );

    await tester.enterText(field('سعر جرام الدهب عيار ٢٤ النهارده'), '٤٠٠٠');
    await tester.pump();
    expect(find.text('مالك لسه ما بلغش النصاب'), findsOneWidget);
    expect(find.text('النصاب: ٣٤٠٬٠٠٠ · مالك: ٠'), findsOneWidget);

    await tester.enterText(field('الفلوس اللي معاك وفي البنك'), '400000');
    await tester.pump();
    expect(find.text('زكاتك: ١٠٬٠٠٠'), findsOneWidget);

    // Silver basis reveals the silver price field.
    await tester.tap(find.text('الفضة'));
    await tester.pump();
    expect(find.text('سعر جرام الفضة النهارده'), findsOneWidget);
    expect(find.text('اكتب سعر جرام الفضة عشان نكمّل الحساب'), findsOneWidget);

    await tester.ensureVisible(find.text('زكاة الفطر'));
    await tester.enterText(field('عدد الأفراد'), '5');
    await tester.enterText(field('المبلغ للفرد'), '35');
    await tester.pump();
    expect(find.text('الإجمالي: ١٧٥'), findsOneWidget);
    expect(find.text('الحاسبة للتقريب · في الحالات الخاصة اسأل أهل العلم'), findsOneWidget);
  });
}
