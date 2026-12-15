import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';

/// One of the names of Allah with its meaning.
class NameCard extends StatelessWidget {
  const NameCard({super.key, required this.name, required this.meaning});

  final String name;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          spacing: 6,
          children: [
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppText.uthmaniFont,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
            Text(
              meaning,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                height: 1.7,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
