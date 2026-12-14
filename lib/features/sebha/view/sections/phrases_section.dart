import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/sebha_phrase.dart';
import '../cubit/sebha_cubit.dart';
import '../cubit/sebha_state.dart';
import '../widgets/phrase_card.dart';

/// Two-column grid of phrases. Long-press deletes a custom phrase.
class PhrasesSection extends StatelessWidget {
  const PhrasesSection({super.key, required this.state});

  final SebhaState state;

  @override
  Widget build(BuildContext context) {
    final phrases = state.phrases;
    return Column(
      spacing: AppSpacing.sm,
      children: [
        for (var i = 0; i < phrases.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Expanded(child: _card(context, phrases[i])),
                Expanded(
                  child: i + 1 < phrases.length
                      ? _card(context, phrases[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _card(BuildContext context, SebhaPhrase phrase) {
    final cubit = context.read<SebhaCubit>();
    return PhraseCard(
      phrase: phrase,
      todayCount: state.todayFor(phrase.id),
      selected: phrase.id == state.selectedId,
      onTap: () => cubit.selectPhrase(phrase.id),
      onLongPress: phrase.isCustom ? () => _confirmDelete(context, phrase) : null,
    );
  }

  Future<void> _confirmDelete(BuildContext context, SebhaPhrase phrase) async {
    final cubit = context.read<SebhaCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الذكر؟'),
        content: Text('هيتشال «${phrase.text}» من القائمة.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('حذف')),
        ],
      ),
    );
    if (ok == true) await cubit.deleteCustomPhrase(phrase.id);
  }
}
