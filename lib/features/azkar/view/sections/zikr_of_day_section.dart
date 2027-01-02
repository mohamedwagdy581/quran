import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_radius.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/app_links.dart';
import '../../../../core/utils/arabic_text.dart';
import '../cubit/azkar_home_cubit.dart';
import '../widgets/azkar_fonts.dart';

class ZikrOfDaySection extends StatelessWidget {
  const ZikrOfDaySection({super.key});

  @override
  Widget build(BuildContext context) {
    final zikr = context.select((AzkarHomeCubit c) => c.state.zikrOfDay);
    final fontSize = context.select(
      (AppSettingsCubit c) => c.state.quranFontSize,
    );
    if (zikr == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ذكر اليوم',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    AppLinks.shareText('${zikr.text}\n\n— ذكر اليوم'),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('مشاركة'),
              ),
            ],
          ),
          Text(zikr.text, style: AzkarFonts.zikr(fontSize)),
          Text(
            zikr.count == 1
                ? 'يُقال مرة واحدة'
                : 'يُقال ${ArabicText.count(zikr.count, ArabicText.time)}',
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
