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
            ButtonSegment(value: NisabBasis.gold, label: Text('الدهب')),
            ButtonSegment(value: NisabBasis.silver, label: Text('الفضة')),
          ],
          selected: {input.basis},
          onSelectionChanged: (s) => cubit.setBasis(s.first),
        ),
        Text(
          input.basis == NisabBasis.gold
              ? 'نصاب الدهب = ٨٥ جرام عيار ٢٤.'
              : 'نصاب الفضة = ٥٩٥ جرام، وهو أقل فبيوجّب الزكاة على مال أقل — الأحوط للفقير.',
          style: muted,
        ),
        ZakatNumberField(
          label: 'سعر جرام الدهب عيار ٢٤ النهارده',
          hint: 'مثلاً ٤٥٠٠',
          onChanged: (v) => cubit.setField(ZakatField.goldPrice, v),
        ),
        if (input.needsSilverPrice)
          ZakatNumberField(
            label: 'سعر جرام الفضة النهارده',
            hint: 'مثلاً ٥٥',
            onChanged: (v) => cubit.setField(ZakatField.silverPrice, v),
          ),
        ZakatNumberField(
          label: 'الفلوس اللي معاك وفي البنك',
          onChanged: (v) => cubit.setField(ZakatField.cash, v),
        ),
        ZakatNumberField(
          label: 'الدهب اللي عندك للادخار',
          suffix: 'جرام',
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
          label: 'الفضة اللي عندك (اختياري)',
          suffix: 'جرام',
          onChanged: (v) => cubit.setField(ZakatField.silverGrams, v),
        ),
        ZakatNumberField(
          label: 'قيمة بضاعة التجارة',
          onChanged: (v) => cubit.setField(ZakatField.tradeGoods, v),
        ),
        ZakatNumberField(
          label: 'فلوس ليك عند الناس ومتوقع ترجع',
          onChanged: (v) => cubit.setField(ZakatField.receivables, v),
        ),
        ZakatNumberField(
          label: 'ديون عليك لازم تتسدد دلوقتي',
          onChanged: (v) => cubit.setField(ZakatField.debts, v),
        ),
      ],
    );
  }
}
