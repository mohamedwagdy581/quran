import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_text.dart';
import '../cubit/sebha_cubit.dart';
import '../cubit/sebha_state.dart';
import '../widgets/counter_button.dart';

/// Big counter button plus the hint under it.
class CounterSection extends StatelessWidget {
  const CounterSection({super.key, required this.state});

  final SebhaState state;

  void _tap(BuildContext context) {
    final cubit = context.read<SebhaCubit>();
    if (cubit.increment()) {
      HapticFeedback.heavyImpact();
      AppSnackbar.show(context, 'اكتمل ${ArabicText.digits(cubit.state.target)} ✓');
    } else {
      HapticFeedback.lightImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = state.hasTarget
        ? '${ArabicText.digits(state.roundCount)} / ${ArabicText.digits(state.target)}'
        : 'بدون هدف';
    final hint = state.hasCustomPhrases
        ? 'اضغط على الدايرة · اضغط مطولًا على ذكرك عشان تحذفه'
        : 'اضغط على الدايرة · اهتزاز خفيف مع كل ضغطة وأطول عند الهدف';

    return Column(
      spacing: AppSpacing.md,
      children: [
        CounterButton(
          count: state.count,
          phrase: state.selected.text,
          goalLabel: goal,
          progress: state.progress,
          onTap: () => _tap(context),
        ),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
