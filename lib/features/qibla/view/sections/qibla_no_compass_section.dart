import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/qibla_math.dart';
import '../cubit/qibla_state.dart';
import '../widgets/qibla_stats_row.dart';

/// No compass sensor: show the static qibla angle and how to use it.
class QiblaNoCompassSection extends StatelessWidget {
  const QiblaNoCompassSection({super.key, required this.state});

  static const title = 'الجهاز ده مفيهوش بوصلة';

  final QiblaState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final deg = ArabicText.digits(state.qibla.round() % 360);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Icon(Icons.explore_off_outlined, size: 56, color: scheme.onSurfaceVariant),
        const SizedBox(height: AppSpacing.md),
        Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'مش هنقدر نلف معاك، بس دي زاوية القبلة من مكانك:',
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(18)),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              Text(
                '$deg درجة',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: scheme.onTertiaryContainer),
              ),
              Text(
                'ناحية ${QiblaMath.cardinal(state.qibla)} تقريباً',
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        QiblaStatsRow(qibla: state.qibla, distanceKm: state.distanceKm),
        const SizedBox(height: AppSpacing.lg),
        Text('تستخدمها إزاي؟', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        _Step(n: 1, text: 'اعرف اتجاه الشمال (من بوصلة عادية أو من خريطة).'),
        _Step(n: 2, text: 'اقف ووشّك ناحية الشمال.'),
        _Step(n: 3, text: 'لف ناحية اليمين (مع عقارب الساعة) $deg درجة، وده اتجاه القبلة.'),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text});

  final int n;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: scheme.primary,
            child: Text(ArabicText.digits(n), style: TextStyle(fontSize: 12, color: scheme.onPrimary)),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
