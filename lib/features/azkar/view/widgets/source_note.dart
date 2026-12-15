import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';

/// Small centred line naming where the content was taken from.
class SourceNote extends StatelessWidget {
  const SourceNote(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(
        'المصدر: $source',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
