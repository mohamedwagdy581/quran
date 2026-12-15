import 'package:equatable/equatable.dart';

/// Which metal's value sets the nisab.
enum NisabBasis {
  /// 85 g of 24k gold (common default).
  gold,

  /// 595 g of silver — lower threshold, "الأحوط للفقير".
  silver,
}

/// Karat of saved gold; converted to its 24k equivalent by `karat / 24`.
enum GoldKarat {
  k24(24),
  k21(21),
  k18(18);

  const GoldKarat(this.value);

  final int value;
}

/// All calculator inputs, in the user's currency (amounts) or grams.
class ZakatInput extends Equatable {
  const ZakatInput({
    this.goldPricePerGram = 0,
    this.silverPricePerGram = 0,
    this.basis = NisabBasis.gold,
    this.cash = 0,
    this.goldGrams = 0,
    this.goldKarat = GoldKarat.k24,
    this.silverGrams = 0,
    this.tradeGoods = 0,
    this.receivables = 0,
    this.debts = 0,
  });

  /// Price of one gram of 24k gold. Required.
  final double goldPricePerGram;

  /// Price of one gram of silver. Required for the silver nisab or when
  /// [silverGrams] > 0.
  final double silverPricePerGram;
  final NisabBasis basis;

  /// Cash in hand and in the bank.
  final double cash;

  /// Gold kept for saving, in grams of [goldKarat].
  final double goldGrams;
  final GoldKarat goldKarat;
  final double silverGrams;

  /// Value of trade goods.
  final double tradeGoods;

  /// Money owed to the user that they expect to get back.
  final double receivables;

  /// Debts due now; subtracted.
  final double debts;

  /// Whether a silver price is needed to finish the calculation.
  bool get needsSilverPrice => basis == NisabBasis.silver || silverGrams > 0;

  ZakatInput copyWith({
    double? goldPricePerGram,
    double? silverPricePerGram,
    NisabBasis? basis,
    double? cash,
    double? goldGrams,
    GoldKarat? goldKarat,
    double? silverGrams,
    double? tradeGoods,
    double? receivables,
    double? debts,
  }) =>
      ZakatInput(
        goldPricePerGram: goldPricePerGram ?? this.goldPricePerGram,
        silverPricePerGram: silverPricePerGram ?? this.silverPricePerGram,
        basis: basis ?? this.basis,
        cash: cash ?? this.cash,
        goldGrams: goldGrams ?? this.goldGrams,
        goldKarat: goldKarat ?? this.goldKarat,
        silverGrams: silverGrams ?? this.silverGrams,
        tradeGoods: tradeGoods ?? this.tradeGoods,
        receivables: receivables ?? this.receivables,
        debts: debts ?? this.debts,
      );

  @override
  List<Object?> get props => [
        goldPricePerGram,
        silverPricePerGram,
        basis,
        cash,
        goldGrams,
        goldKarat,
        silverGrams,
        tradeGoods,
        receivables,
        debts,
      ];
}

enum ZakatStatus { missingGoldPrice, missingSilverPrice, belowNisab, due }

class ZakatResult extends Equatable {
  const ZakatResult({required this.status, this.nisab = 0, this.netWealth = 0, this.zakat = 0});

  final ZakatStatus status;

  /// Nisab value in the user's currency.
  final double nisab;

  /// Zakatable wealth after debts, never negative.
  final double netWealth;

  /// Zakat due (0 unless [status] is [ZakatStatus.due]).
  final double zakat;

  bool get isDue => status == ZakatStatus.due;

  @override
  List<Object?> get props => [status, nisab, netWealth, zakat];
}

/// Pure zakat-al-mal and zakat-al-fitr arithmetic.
abstract final class ZakatCalculator {
  static const rate = 0.025;
  static const goldNisabGrams = 85.0;
  static const silverNisabGrams = 595.0;

  /// Grams of [karat] gold expressed as grams of 24k.
  static double gold24Equivalent(double grams, GoldKarat karat) => grams * karat.value / 24;

  static ZakatResult calculate(ZakatInput i) {
    if (i.goldPricePerGram <= 0) return const ZakatResult(status: ZakatStatus.missingGoldPrice);
    if (i.needsSilverPrice && i.silverPricePerGram <= 0) {
      return const ZakatResult(status: ZakatStatus.missingSilverPrice);
    }
    final nisab = i.basis == NisabBasis.gold
        ? goldNisabGrams * i.goldPricePerGram
        : silverNisabGrams * i.silverPricePerGram;
    final gross = i.cash +
        gold24Equivalent(i.goldGrams, i.goldKarat) * i.goldPricePerGram +
        i.silverGrams * i.silverPricePerGram +
        i.tradeGoods +
        i.receivables;
    final net = gross - i.debts;
    final netWealth = net > 0 ? net : 0.0;
    final due = netWealth > 0 && netWealth >= nisab;
    return ZakatResult(
      status: due ? ZakatStatus.due : ZakatStatus.belowNisab,
      nisab: nisab,
      netWealth: netWealth,
      zakat: due ? netWealth * rate : 0,
    );
  }

  /// Zakat al-Fitr total: [people] × [perPerson] (negative inputs count as 0).
  static double fitr(int people, double perPerson) => people <= 0 || perPerson <= 0 ? 0 : people * perPerson;
}
