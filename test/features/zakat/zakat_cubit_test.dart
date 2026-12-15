import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/zakat/domain/zakat_calculator.dart';
import 'package:quran/features/zakat/view/cubit/zakat_cubit.dart';

void main() {
  test('parses Arabic digits and recomputes live', () {
    final cubit = ZakatCubit();
    addTearDown(cubit.close);
    expect(cubit.state.result.status, ZakatStatus.missingGoldPrice);

    cubit.setField(ZakatField.goldPrice, '٤٠٠٠');
    expect(cubit.state.input.goldPricePerGram, 4000);
    expect(cubit.state.result.status, ZakatStatus.belowNisab);

    cubit.setField(ZakatField.cash, '٤٠٠٬٠٠٠');
    expect(cubit.state.result.isDue, isTrue);
    expect(cubit.state.result.zakat, 10000);

    cubit.setField(ZakatField.debts, '100000');
    expect(cubit.state.result.netWealth, 300000);
    expect(cubit.state.result.isDue, isFalse);
  });

  test('basis, karat and every field are wired', () {
    final cubit = ZakatCubit();
    addTearDown(cubit.close);
    cubit
      ..setField(ZakatField.goldPrice, '1000')
      ..setField(ZakatField.goldGrams, '24')
      ..setKarat(GoldKarat.k18)
      ..setField(ZakatField.silverGrams, '10')
      ..setField(ZakatField.silverPrice, '5')
      ..setField(ZakatField.tradeGoods, '100')
      ..setField(ZakatField.receivables, '200');
    // 18000 + 50 + 100 + 200
    expect(cubit.state.result.netWealth, 18350);

    cubit.setBasis(NisabBasis.silver);
    expect(cubit.state.input.basis, NisabBasis.silver);
    expect(cubit.state.result.nisab, 2975);
    expect(cubit.state.result.isDue, isTrue);
  });

  test('zakat al-fitr is independent of the main calculation', () {
    final cubit = ZakatCubit();
    addTearDown(cubit.close);
    cubit
      ..setFitrPeople('٤')
      ..setFitrPerPerson('٣٥٫٥');
    expect(cubit.state.fitrTotal, 142);
    cubit.setField(ZakatField.goldPrice, '1000');
    expect(cubit.state.fitrTotal, 142, reason: 'kept across main input changes');
  });
}
