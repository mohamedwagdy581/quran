import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';

/// Figure-8 calibration tip; highlighted when the compass reports poor accuracy.
class CalibrationHint extends StatelessWidget {
  const CalibrationHint({super.key, required this.prominent});

  static const text = 'إن لم تكن البوصلة دقيقة، فحرّك الهاتف على شكل الرقم 8 لمعايرتها';

  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (!prominent) {
      return Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      );
    }
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(Icons.screen_rotation_alt, color: scheme.onTertiaryContainer),
          Expanded(
            child: Text(
              'تحتاج البوصلة إلى معايرة. $text',
              style: TextStyle(fontWeight: FontWeight.w600, color: scheme.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
