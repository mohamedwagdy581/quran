import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/arabic_number.dart';
import '../cubit/zakat_cubit.dart';
import '../widgets/zakat_number_field.dart';

/// Zakat al-Fitr: people × per-person amount.
class ZakatFitrSection extends StatelessWidget {
  const ZakatFitrSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ZakatCubit>();
    final total = context.select((ZakatCubit c) => c.state.fitrTotal);
    final scheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.md, children: [
          const Text('زكاة الفطر', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          Text('المبلغ الرسمي للفرد بيختلف من بلد للتاني، اكتبه زي ما الجهة الرسمية في بلدك أعلنته.',
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
          Row(crossAxisAlignment: CrossAxisAlignment.end, spacing: AppSpacing.md, children: [
            Expanded(
              child: ZakatNumberField(label: 'عدد الأفراد', decimal: false, onChanged: cubit.setFitrPeople),
            ),
            Expanded(
              child: ZakatNumberField(label: 'المبلغ للفرد', onChanged: cubit.setFitrPerPerson),
            ),
          ]),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Text(
              'الإجمالي: ${ArabicNumber.format(total)}',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onTertiaryContainer, fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ]),
      ),
    );
  }
}
