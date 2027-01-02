import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';

/// Qibla angle · your heading · distance to Makkah.
class QiblaStatsRow extends StatelessWidget {
  const QiblaStatsRow({super.key, required this.qibla, required this.distanceKm, this.heading});

  final double qibla;
  final double distanceKm;

  /// Null hides the heading cell (no compass).
  final double? heading;

  @override
  Widget build(BuildContext context) {
    final h = heading;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        _Stat(label: 'زاوية القبلة', value: '${_deg(qibla)} درجة'),
        if (h != null) _Stat(label: 'اتجاهك', value: '${_deg(h)} درجة'),
        _Stat(label: 'المسافة إلى مكة', value: '${ArabicText.digits(distanceKm.round())} كم'),
      ],
    );
  }

  static String _deg(double d) => ArabicText.digits(d.round() % 360);
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label, value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
        decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(14)),
        child: Column(
          spacing: AppSpacing.xs,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
