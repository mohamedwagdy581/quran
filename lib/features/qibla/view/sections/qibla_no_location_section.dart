import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';

/// Empty state when no prayer location is saved yet.
class QiblaNoLocationSection extends StatelessWidget {
  const QiblaNoLocationSection({super.key, required this.onPickLocation});

  static const button = 'حدد موقعك';

  final VoidCallback onPickLocation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Icon(Icons.location_off_outlined, size: 56, color: scheme.onSurfaceVariant),
            Text('محتاجين نعرف إنت فين', style: Theme.of(context).textTheme.titleLarge),
            Text(
              'عشان نحسب اتجاه القبلة والمسافة لمكة من مكانك.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton.icon(
              onPressed: onPickLocation,
              icon: const Icon(Icons.my_location),
              label: const Text(button),
            ),
          ],
        ),
      ),
    );
  }
}
