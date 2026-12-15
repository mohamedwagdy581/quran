import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/app_links.dart';
import '../../domain/models/quran_dua.dart';
import '../widgets/azkar_fonts.dart';
import '../widgets/quran_ayah_card.dart';
import 'content_region.dart';

class QuranDuasSection extends StatelessWidget {
  const QuranDuasSection({super.key});

  @override
  Widget build(BuildContext context) {
    final fontSize = context.select(
      (AppSettingsCubit c) => c.state.quranFontSize,
    );
    final style = AzkarFonts.quran(fontSize);
    return ContentRegion<List<QuranDua>>(
      builder: (context, duas) => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: duas.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, i) {
          final dua = duas[i];
          return QuranAyahCard(
            dua: dua,
            textStyle: style,
            onShare: () => AppLinks.shareText(
              '﴿${dua.plain}﴾\n[${QuranAyahCard.reference(dua)}]',
            ),
          );
        },
      ),
    );
  }
}
