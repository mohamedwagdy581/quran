import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/arabic_number.dart';
import '../../domain/zakat_calculator.dart';
import '../cubit/zakat_cubit.dart';

/// Live result: nisab, net wealth and the zakat due (or "below nisab").
class ZakatResultCard extends StatelessWidget {
  const ZakatResultCard({super.key});

  @override
  Widget build(BuildContext context) {
    final r = context.select((ZakatCubit c) => c.state.result);
    final scheme = Theme.of(context).colorScheme;
    final f = ArabicNumber.format;

    final (Color bg, Color fg) =
        r.isDue ? (scheme.primary, scheme.onPrimary) : (scheme.surfaceContainerHigh, scheme.onSurface);

    final String? missing = switch (r.status) {
      ZakatStatus.missingGoldPrice => 'اكتب سعر جرام الدهب عشان نحسب النصاب',
      ZakatStatus.missingSilverPrice => 'اكتب سعر جرام الفضة عشان نكمّل الحساب',
      _ => null,
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: missing != null
          ? Text(missing, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant))
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.xs, children: [
              Text('النصاب: ${f(r.nisab)} · مالك: ${f(r.netWealth)}',
                  style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13)),
              Text(
                r.isDue ? 'زكاتك: ${f(r.zakat)}' : 'مالك لسه ما بلغش النصاب',
                style: TextStyle(color: fg, fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ]),
    );
  }
}
