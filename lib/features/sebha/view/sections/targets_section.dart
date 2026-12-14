import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/repos/sebha_repo.dart';
import '../cubit/sebha_cubit.dart';

/// ٣٣ / ١٠٠ / ١٠٠٠ / ∞ pills. Changing the target resets the counter.
class TargetsSection extends StatelessWidget {
  const TargetsSection({super.key, required this.target});

  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        Text('الهدف', style: theme.textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
        for (final t in SebhaRepo.targets)
          ChoiceChip(
            label: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28),
              child: Text(t == 0 ? '∞' : ArabicText.digits(t), textAlign: TextAlign.center),
            ),
            tooltip: t == 0 ? 'بدون هدف' : null,
            selected: t == target,
            showCheckmark: false,
            selectedColor: cs.primary,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: t == target ? cs.onPrimary : cs.onSurface,
            ),
            side: BorderSide(color: t == target ? cs.primary : cs.outlineVariant, width: 1.5),
            shape: const StadiumBorder(),
            onSelected: (_) => context.read<SebhaCubit>().setTarget(t),
          ),
      ],
    );
  }
}
