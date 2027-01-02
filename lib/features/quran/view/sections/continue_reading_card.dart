import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/relative_time.dart';
import '../cubit/quran_index_cubit.dart';

/// "تابع من حيث توقفت" — opens the reader at the saved position.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key, required this.onOpen});

  /// Opens the reader at (surah, ayah).
  final void Function(int surah, int? ayah) onOpen;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<QuranIndexCubit>().state;
    final last = state.lastRead;
    final scheme = Theme.of(context).colorScheme;
    final onPrimary = scheme.onPrimary;

    final String title, subtitle;
    if (last == null || state.surahs.isEmpty) {
      title = 'ابدأ القراءة';
      subtitle = 'سورة الفاتحة · صفحة ١';
    } else {
      title = 'سورة ${state.surahs[last.ref.surah - 1].nameAr}';
      subtitle = 'آية ${ArabicText.digits(last.ref.ayah)} · صفحة ${ArabicText.digits(last.page)} · '
          '${RelativeTime.ago(last.at)}';
    }

    return Material(
      color: scheme.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => last == null ? onOpen(1, null) : onOpen(last.ref.surah, last.ref.ayah),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            spacing: AppSpacing.md,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: onPrimary.withValues(alpha: .18),
                child: Icon(Icons.menu_book, color: onPrimary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      last == null ? 'مصحفك بين يديك' : 'تابع من حيث توقفت',
                      style: TextStyle(color: onPrimary.withValues(alpha: .85), fontSize: 13),
                    ),
                    Text(title, style: TextStyle(color: onPrimary, fontSize: 21, fontWeight: FontWeight.w700)),
                    Text(subtitle, style: TextStyle(color: onPrimary.withValues(alpha: .85), fontSize: 13)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}
