import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/tajweed.dart';
import 'tajweed_colors.dart';

/// What each colour on the tajweed page means.
class TajweedLegend extends StatelessWidget {
  const TajweedLegend({super.key});

  static String label(TajweedRule rule) => switch (rule) {
        TajweedRule.ghunnah => 'غنّة وإخفاء وإدغام',
        TajweedRule.qalqalah => 'قلقلة',
        TajweedRule.madd2 => 'مدّ حركتين',
        TajweedRule.madd246 => 'مدّ ٢ أو ٤ أو ٦',
        TajweedRule.madd45 => 'مدّ ٤ أو ٥',
        TajweedRule.madd6 => 'مدّ ٦ لزومًا',
        TajweedRule.silent => 'ما لا يُنطق',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = TajweedColors.forBrightness(theme.brightness);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: 2,
      children: [
        for (final rule in TajweedRule.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: colors.of(rule), shape: BoxShape.circle),
              ),
              Text(label(rule), style: TextStyle(fontSize: 11.5, color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
      ],
    );
  }
}
