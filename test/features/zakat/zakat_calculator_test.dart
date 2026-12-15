import 'package:flutter_test/flutter_test.dart';
import 'package:quran/features/zakat/domain/arabic_number.dart';
import 'package:quran/features/zakat/domain/zakat_calculator.dart';

void main() {
  group('ArabicNumber.parse', () {
    test('Western and Arabic-Indic digits', () {
      expect(ArabicNumber.parse('4500'), 4500);
      expect(ArabicNumber.parse('٤٥٠٠'), 4500);
      expect(ArabicNumber.parse('۴۵۰۰'), 4500);
      expect(ArabicNumber.parse('٤٥٠٠٫٥'), 4500.5);
      expect(ArabicNumber.parse('4500.25'), 4500.25);
      expect(ArabicNumber.parse('١٬٢٣٤٬٥٦٧'), 1234567);
      expect(ArabicNumber.parse('1,234,567.5'), 1234567.5);
      expect(ArabicNumber.parse(' ١٢ ٣٤٥ '), 12345);
    });

    test('empty, invalid and negative give 0', () {
      expect(ArabicNumber.parse(''), 0);
      expect(ArabicNumber.parse('abc'), 0);
      expect(ArabicNumber.parse('1.2.3'), 0);
      expect(ArabicNumber.parse('-5'), 0);
    });
  });

  test('ArabicNumber.format groups thousands and uses Arabic separators', () {
    expect(ArabicNumber.format(0), '٠');
    expect(ArabicNumber.format(999), '٩٩٩');
    expect(ArabicNumber.format(1000), '١٬٠٠٠');
    expect(ArabicNumber.format(1234567.891), '١٬٢٣٤٬٥٦٧٫٨٩');
    expect(ArabicNumber.format(9562.5), '٩٬٥٦٢٫٥');
    expect(ArabicNumber.format(12.004), '١٢');
    expect(ArabicNumber.format(-1500), '-١٬٥٠٠');
  });

  group('ZakatCalculator', () {
    test('missing prices', () {
      expect(ZakatCalculator.calculate(const ZakatInput(cash: 1e6)).status, ZakatStatus.missingGoldPrice);
      expect(
        ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: 4000, basis: NisabBasis.silver)).status,
        ZakatStatus.missingSilverPrice,
      );
      expect(
        ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: 4000, silverGrams: 100)).status,
        ZakatStatus.missingSilverPrice,
      );
    });

    test('nisab boundary (gold)', () {
      const price = 4000.0; // nisab = 340,000
      final below = ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: price, cash: 339999.99));
      expect(below.nisab, 340000);
      expect(below.status, ZakatStatus.belowNisab);
      expect(below.zakat, 0);

      final at = ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: price, cash: 340000));
      expect(at.status, ZakatStatus.due);
      expect(at.zakat, closeTo(8500, 1e-9));
    });

    test('karat conversion to 24k', () {
      expect(ZakatCalculator.gold24Equivalent(24, GoldKarat.k21), 21);
      expect(ZakatCalculator.gold24Equivalent(100, GoldKarat.k18), 75);
      expect(ZakatCalculator.gold24Equivalent(10, GoldKarat.k24), 10);

      // 100 g of 21k = 87.5 g of 24k -> above the 85 g nisab.
      final r21 = ZakatCalculator.calculate(
          const ZakatInput(goldPricePerGram: 1000, goldGrams: 100, goldKarat: GoldKarat.k21));
      expect(r21.netWealth, 87500);
      expect(r21.isDue, isTrue);
      expect(r21.zakat, closeTo(2187.5, 1e-9));

      // 100 g of 18k = 75 g of 24k -> below.
      final r18 = ZakatCalculator.calculate(
          const ZakatInput(goldPricePerGram: 1000, goldGrams: 100, goldKarat: GoldKarat.k18));
      expect(r18.netWealth, 75000);
      expect(r18.isDue, isFalse);
    });

    test('all assets summed, debts subtracted, negative clamps to 0', () {
      final r = ZakatCalculator.calculate(const ZakatInput(
        goldPricePerGram: 1000,
        silverPricePerGram: 10,
        cash: 50000,
        goldGrams: 10,
        silverGrams: 100,
        tradeGoods: 20000,
        receivables: 15000,
        debts: 5000,
      ));
      // 50000 + 10000 + 1000 + 20000 + 15000 - 5000
      expect(r.netWealth, 91000);
      expect(r.isDue, isTrue);
      expect(r.zakat, closeTo(2275, 1e-9));

      final neg = ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: 1000, cash: 1000, debts: 5000));
      expect(neg.netWealth, 0);
      expect(neg.zakat, 0);
      expect(neg.status, ZakatStatus.belowNisab);
    });

    test('silver nisab is lower and makes zakat due earlier', () {
      const input = ZakatInput(goldPricePerGram: 4000, silverPricePerGram: 50, cash: 100000);
      final gold = ZakatCalculator.calculate(input);
      expect(gold.isDue, isFalse);

      final silver = ZakatCalculator.calculate(input.copyWith(basis: NisabBasis.silver));
      expect(silver.nisab, 29750); // 595 × 50
      expect(silver.isDue, isTrue);
      expect(silver.zakat, 2500);
    });

    test('zero wealth with zero nisab is never due', () {
      final r = ZakatCalculator.calculate(const ZakatInput(goldPricePerGram: 1000));
      expect(r.isDue, isFalse);
    });

    test('zakat al-fitr', () {
      expect(ZakatCalculator.fitr(5, 35), 175);
      expect(ZakatCalculator.fitr(0, 35), 0);
      expect(ZakatCalculator.fitr(3, 0), 0);
      expect(ZakatCalculator.fitr(-1, 10), 0);
    });
  });
}
