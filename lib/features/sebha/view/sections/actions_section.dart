import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../cubit/sebha_cubit.dart';
import '../widgets/add_phrase_dialog.dart';

/// "تصفير العداد" and "+ ذكر من عندك".
class ActionsSection extends StatelessWidget {
  const ActionsSection({super.key});

  Future<void> _addPhrase(BuildContext context) async {
    final cubit = context.read<SebhaCubit>();
    final text = await AddPhraseDialog.show(
      context,
      validate: cubit.validatePhrase,
      maxLength: SebhaCubit.maxPhraseLength,
    );
    if (text != null) await cubit.addCustomPhrase(text);
  }

  @override
  Widget build(BuildContext context) {
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
      textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
    );
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: OutlinedButton(
            style: style,
            onPressed: () => context.read<SebhaCubit>().resetCount(),
            child: const Text('تصفير العداد'),
          ),
        ),
        Expanded(
          child: OutlinedButton(
            style: style,
            onPressed: () => _addPhrase(context),
            child: const Text('+ ذكر من عندك'),
          ),
        ),
      ],
    );
  }
}
