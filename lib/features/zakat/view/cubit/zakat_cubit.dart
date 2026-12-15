import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/arabic_number.dart';
import '../../domain/zakat_calculator.dart';

/// Numeric text fields of the calculator.
enum ZakatField { goldPrice, silverPrice, cash, goldGrams, silverGrams, tradeGoods, receivables, debts }

class ZakatState extends Equatable {
  const ZakatState({
    this.input = const ZakatInput(),
    this.result = const ZakatResult(status: ZakatStatus.missingGoldPrice),
    this.fitrPeople = 0,
    this.fitrPerPerson = 0,
  });

  final ZakatInput input;
  final ZakatResult result;
  final int fitrPeople;
  final double fitrPerPerson;

  double get fitrTotal => ZakatCalculator.fitr(fitrPeople, fitrPerPerson);

  @override
  List<Object?> get props => [input, result, fitrPeople, fitrPerPerson];
}

/// Holds parsed inputs; every change recomputes the result live.
class ZakatCubit extends Cubit<ZakatState> {
  ZakatCubit() : super(const ZakatState());

  /// [raw] may use Arabic-Indic or Western digits.
  void setField(ZakatField field, String raw) {
    final v = ArabicNumber.parse(raw);
    final i = state.input;
    _emitInput(switch (field) {
      ZakatField.goldPrice => i.copyWith(goldPricePerGram: v),
      ZakatField.silverPrice => i.copyWith(silverPricePerGram: v),
      ZakatField.cash => i.copyWith(cash: v),
      ZakatField.goldGrams => i.copyWith(goldGrams: v),
      ZakatField.silverGrams => i.copyWith(silverGrams: v),
      ZakatField.tradeGoods => i.copyWith(tradeGoods: v),
      ZakatField.receivables => i.copyWith(receivables: v),
      ZakatField.debts => i.copyWith(debts: v),
    });
  }

  void setBasis(NisabBasis basis) => _emitInput(state.input.copyWith(basis: basis));

  void setKarat(GoldKarat karat) => _emitInput(state.input.copyWith(goldKarat: karat));

  void setFitrPeople(String raw) => emit(ZakatState(
        input: state.input,
        result: state.result,
        fitrPeople: ArabicNumber.parse(raw).floor(),
        fitrPerPerson: state.fitrPerPerson,
      ));

  void setFitrPerPerson(String raw) => emit(ZakatState(
        input: state.input,
        result: state.result,
        fitrPeople: state.fitrPeople,
        fitrPerPerson: ArabicNumber.parse(raw),
      ));

  void _emitInput(ZakatInput input) => emit(ZakatState(
        input: input,
        result: ZakatCalculator.calculate(input),
        fitrPeople: state.fitrPeople,
        fitrPerPerson: state.fitrPerPerson,
      ));
}
