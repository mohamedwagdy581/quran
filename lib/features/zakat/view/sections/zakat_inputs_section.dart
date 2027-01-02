import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/zakat_calculator.dart';
import '../cubit/zakat_cubit.dart';
import '../widgets/zakat_number_field.dart';

/// Nisab basis choice and all wealth inputs.
class ZakatInputsSection extends StatelessWidget {
  const ZakatInputsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ZakatCubit>();
    final input = context.select((ZakatCubit c) => c.state.input);
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const Text('النصاب على أساس', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        SegmentedButton<NisabBasis>(
          segments: const [
            ButtonSegment(value: NisabBasis.gold, label: Text('الذهب')),
            ButtonSegment(value: NisabBasis.silver, label: Text('الفضة')),
          ],
          selected: {input.basis},
          onSelectionChanged: (s) => cubit.setBasis(s.first),
        ),
        Text(
          input.basis == NisabBasis.gold
              ? 'نصاب الذهب = ٨٥ غرامًا عيار ٢٤.'
              : 'نصاب الفضة = ٥٩٥ غرامًا، وهو أقل قيمة فتجب به الزكاة في مال أقل، وهو الأحوط للفقير.',
          style: muted,
        ),
        ZakatNumberField(
          label: 'سعر غرام الذهب عيار ٢٤ اليوم',
          hint: 'مثلًا ٤٥٠٠',
          onChanged: (v) => cubit.setField(ZakatField.goldPrice, v),
        ),
        if (input.needsSilverPrice)
          ZakatNumberField(
            label: 'سعر غرام الفضة اليوم',
            hint: 'مثلًا ٥٥',
            onChanged: (v) => cubit.setField(ZakatField.silverPrice, v),
          ),
        ZakatNumberField(
          label: 'النقود التي معك وفي البنك',
          onChanged: (v) => cubit.setField(ZakatField.cash, v),
        ),
        ZakatNumberField(
          label: 'الذهب الذي تدّخره',
          suffix: 'غرام',
          onChanged: (v) => cubit.setField(ZakatField.goldGrams, v),
        ),
        Row(spacing: AppSpacing.sm, children: [
          Text('العيار', style: muted),
          Expanded(
            child: SegmentedButton<GoldKarat>(
              showSelectedIcon: false,
              segments: [
                for (final k in GoldKarat.values) ButtonSegment(value: k, label: Text(ArabicText.digits(k.value))),
              ],
              selected: {input.goldKarat},
              onSelectionChanged: (s) => cubit.setKarat(s.first),
            ),
          ),
        ]),
        ZakatNumberField(
          label: 'الفضة التي لديك (اختياري)',
          suffix: 'غرام',
          onChanged: (v) => cubit.setField(ZakatField.silverGrams, v),
        ),
        ZakatNumberField(
          label: 'قيمة بضاعة التجارة',
          onChanged: (v) => cubit.setField(ZakatField.tradeGoods, v),
        ),
        ZakatNumberField(
          label: 'ديون لك يُرجى سدادها',
          onChanged: (v) => cubit.setField(ZakatField.receivables, v),
        ),
        ZakatNumberField(
          label: 'ديون عليك حان سدادها',
          onChanged: (v) => cubit.setField(ZakatField.debts, v),
        ),
      ],
    );
  }
}
