import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_spacing.dart';
import '../../../core/utils/arabic_text.dart';
import '../../quran/view/cubit/reader_cubit.dart';
import 'hifz_cubit.dart';
import 'hifz_sheet.dart';

/// Reader bar while reciting from memory.
class HifzAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HifzAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HifzCubit>();
    final ayahs = context.select((HifzCubit c) => c.state.ayahs);
    if (ayahs.isEmpty) return AppBar(toolbarHeight: 64);
    final surahs = context.read<ReaderCubit>().state.surahs;
    final (from, to) = (ayahs.first, ayahs.last);
    return AppBar(
      toolbarHeight: 64,
      centerTitle: false,
      titleSpacing: 0,
      leading: IconButton(tooltip: 'إغلاق التسميع', icon: const Icon(Icons.close), onPressed: cubit.stop),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تسميع ${surahs[from.surahNumber - 1].nameAr}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          Text(
            from == to
                ? 'آية ${ArabicText.digits(from.number)}'
                : 'من آية ${ArabicText.digits(from.number)} إلى ${ArabicText.digits(to.number)}',
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
      actions: [
        IconButton(tooltip: 'من البداية', icon: const Icon(Icons.replay), onPressed: cubit.restart),
        IconButton(
          tooltip: 'تغيير الآيات',
          icon: const Icon(Icons.tune),
          onPressed: () => HifzSheet.show(context, surah: from.surahNumber, from: from.number, to: to.number),
        ),
      ],
    );
  }
}

/// Shows the next word or ayah, and marks a mistake.
class HifzBar extends StatelessWidget {
  const HifzBar({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HifzCubit>();
    final s = context.watch<HifzCubit>().state;
    if (!s.active) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final marked = s.mistakes.contains(s.current);
    final wrong = s.ayahs.where((a) => s.mistakes.contains(a.ref)).length;

    return Material(
      color: scheme.surfaceContainerHigh,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              Text(
                s.done
                    ? wrong == 0
                        ? 'ما شاء الله، أتممت التسميع'
                        : 'أتممت التسميع. آيات للمراجعة: ${ArabicText.digits(wrong)}'
                    : 'اقرأ من حفظك، والمس الصفحة لإظهار الكلمة التالية',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
              ),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  if (s.done)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: cubit.restart,
                        icon: const Icon(Icons.replay),
                        label: const Text('أعد التسميع'),
                      ),
                    )
                  else ...[
                    Expanded(child: FilledButton(onPressed: cubit.nextWord, child: const Text('كلمة'))),
                    Expanded(child: FilledButton.tonal(onPressed: cubit.nextAyah, child: const Text('آية'))),
                  ],
                  IconButton.outlined(
                    tooltip: marked ? 'إزالة علامة الخطأ' : 'أخطأت في هذه الآية',
                    isSelected: marked,
                    style: marked ? IconButton.styleFrom(backgroundColor: scheme.errorContainer) : null,
                    icon: const Icon(Icons.flag_outlined),
                    selectedIcon: Icon(Icons.flag, color: scheme.onErrorContainer),
                    onPressed: cubit.toggleMistake,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
