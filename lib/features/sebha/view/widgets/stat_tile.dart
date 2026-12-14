import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        spacing: AppSpacing.xs / 2,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              ArabicText.digits(value),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
