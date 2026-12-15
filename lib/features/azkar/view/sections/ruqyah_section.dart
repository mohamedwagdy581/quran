import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../azkar_paths.dart';
import '../../domain/models/ruqyah.dart';
import '../widgets/azkar_fonts.dart';
import '../widgets/nav_row_card.dart';
import '../widgets/quran_ayah_card.dart';
import '../widgets/source_note.dart';
import 'content_region.dart';
import 'section_heading.dart';

/// Ruqyah ayahs, then the Hisn al-Muslim chapters that open in the reader.
class RuqyahSection extends StatelessWidget {
  const RuqyahSection({super.key});

  @override
  Widget build(BuildContext context) {
    final fontSize = context.select(
      (AppSettingsCubit c) => c.state.quranFontSize,
    );
    final style = AzkarFonts.quran(fontSize);
    return ContentRegion<Ruqyah>(
      builder: (context, ruqyah) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const SectionHeading('من القرآن الكريم'),
          const SizedBox(height: AppSpacing.sm),
          for (final a in ruqyah.quran) ...[
            QuranAyahCard(dua: a, textStyle: style),
            const SizedBox(height: AppSpacing.md),
          ],
          const SizedBox(height: AppSpacing.sm),
          const SectionHeading('من السنة'),
          const SizedBox(height: AppSpacing.sm),
          for (final c in ruqyah.chapters) ...[
            NavRowCard(
              title: c.title,
              subtitle: '${ArabicText.digits(c.total)} ذكر',
              onTap: () => context.push(AzkarPaths.category(c.id)),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
          ],
          const SourceNote('حصن المسلم'),
        ],
      ),
    );
  }
}
