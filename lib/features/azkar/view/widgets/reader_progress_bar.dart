import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';

/// "done / total" progress with a reset button.
class ReaderProgressBar extends StatelessWidget {
  const ReaderProgressBar({
    super.key,
    required this.done,
    required this.total,
    required this.onReset,
  });

  final int done;
  final int total;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
        Text(
          '${ArabicText.digits(done)} / ${ArabicText.digits(total)}',
          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
        ),
        OutlinedButton(onPressed: onReset, child: const Text('إعادة')),
      ],
    );
  }
}
