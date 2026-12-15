import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../azkar_paths.dart';
import '../../domain/models/azkar_collection.dart';
import '../cubit/azkar_home_cubit.dart';
import '../widgets/section_tile.dart';
import 'today_progress_section.dart';

class AzkarTilesSection extends StatelessWidget {
  const AzkarTilesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select((AzkarHomeCubit c) => c.state.categoriesCount);
    final tiles = [
      (
        'ذ',
        'أذكار المسلم',
        '${ArabicText.digits(count)} أقسام',
        AzkarPaths.list,
        false,
      ),
      ('ﷲ', 'أسماء الله الحسنى', 'مع معانيها', AzkarPaths.names, false),
      ('ع', 'العشرة المبشرون', 'بالجنة', AzkarPaths.mobasharon, false),
      (
        'ص',
        'أذكار الصلاة',
        'من التكبير إلى التسليم',
        AzkarPaths.section(AzkarCollection.prayer),
        true,
      ),
      ('ق', 'أدعية قرآنية', 'من آيات القرآن', AzkarPaths.quranDuas, true),
      (
        'د',
        'أدعية نبوية',
        'من السنة',
        AzkarPaths.section(AzkarCollection.prophetic),
        true,
      ),
      ('ر', 'الرقية الشرعية', 'آيات وأدعية', AzkarPaths.ruqyah, true),
      (
        'م',
        'أذكار المواقف',
        'لكل موقف ذكره',
        AzkarPaths.section(AzkarCollection.situational),
        true,
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final (glyph, title, subtitle, path, isNew) in tiles)
          SectionTile(
            glyph: glyph,
            title: title,
            subtitle: subtitle,
            isNew: isNew,
            onTap: () => openAndRefresh(context, path),
          ),
      ],
    );
  }
}
