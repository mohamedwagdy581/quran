import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../cubit/qibla_state.dart';
import '../widgets/calibration_hint.dart';
import '../widgets/qibla_compass.dart';
import '../widgets/qibla_stats_row.dart';

/// Live compass: status line, dial, stats and calibration hint.
class QiblaCompassSection extends StatelessWidget {
  const QiblaCompassSection({super.key, required this.state});

  static const alignedText = 'أنت متوجّه إلى القبلة ✓';
  static const turnText = 'أدر هاتفك حتى تصبح الكعبة في الأعلى';

  final QiblaState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final aligned = state.aligned;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          aligned ? alignedText : turnText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: aligned ? scheme.primary : scheme.onSurface,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Center(
          child: QiblaCompass(heading: state.heading, qibla: state.qibla, aligned: aligned),
        ),
        const SizedBox(height: AppSpacing.xl),
        QiblaStatsRow(qibla: state.qibla, heading: state.heading, distanceKm: state.distanceKm),
        const SizedBox(height: AppSpacing.lg),
        CalibrationHint(prominent: state.needsCalibration),
      ],
    );
  }
}
