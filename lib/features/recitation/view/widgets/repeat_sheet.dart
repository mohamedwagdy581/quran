import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../cubit/recitation_cubit.dart';
import '../cubit/recitation_state.dart';

/// Repeat the ayah or the surah, and what to do when the surah ends.
class RepeatSheet extends StatelessWidget {
  const RepeatSheet({super.key});

  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => BlocProvider.value(value: context.read<RecitationCubit>(), child: const RepeatSheet()),
      );

  static String countLabel(int n) => switch (n) {
        RecitationState.endless => 'من غير توقف',
        1 => 'مرة واحدة',
        2 => 'مرتين',
        <= 10 => '${ArabicText.digits(n)} مرات',
        _ => '${ArabicText.digits(n)} مرة',
      };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecitationCubit>();
    final s = context.watch<RecitationCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final endless = s.surahRepeat == RecitationState.endless;
    final count = endless ? 1 : s.surahRepeat;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('التكرار والتشغيل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            ListTile(
              leading: const Icon(Icons.repeat),
              title: const Text('تشغيل السورة'),
              subtitle: Text(
                countLabel(s.surahRepeat),
                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.sm,
                children: [
                  IconButton.outlined(
                    tooltip: 'قلّل مرة',
                    icon: const Icon(Icons.remove),
                    onPressed: endless || count <= 1 ? null : () => cubit.setSurahRepeat(count - 1),
                  ),
                  IconButton.outlined(
                    tooltip: 'زوّد مرة',
                    icon: const Icon(Icons.add),
                    onPressed: endless || count >= RecitationState.maxSurahRepeat
                        ? null
                        : () => cubit.setSurahRepeat(count + 1),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.all_inclusive),
              title: const Text('كرر السورة من غير توقف'),
              value: endless,
              onChanged: (on) => cubit.setSurahRepeat(on ? RecitationState.endless : 1),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.playlist_play),
              title: const Text('كمّل على السورة اللي بعدها'),
              subtitle: Text(endless ? 'اقفل التكرار من غير توقف عشان تشتغل' : 'لما السورة وتكرارها يخلصوا'),
              value: s.autoNext && !endless,
              onChanged: endless ? null : cubit.setAutoNext,
            ),
            if (s.autoNext && !endless && count > 1)
              SwitchListTile(
                secondary: const Icon(Icons.repeat_on_outlined),
                title: const Text('كرر كل السور بنفس العدد'),
                subtitle: Text(
                  s.repeatEach
                      ? 'كل سورة هتشتغل ${countLabel(count)}'
                      : 'التكرار للسورة اللي اخترتها بس، واللي بعدها مرة واحدة',
                ),
                value: s.repeatEach,
                onChanged: cubit.setRepeatEach,
              ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.repeat_one),
              title: const Text('كرر الآية الحالية'),
              subtitle: const Text('هتفضل على نفس الآية لحد ما تقفله'),
              value: s.repeatOne,
              onChanged: (_) => cubit.toggleRepeat(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}
