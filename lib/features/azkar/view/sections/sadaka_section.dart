import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_radius.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../domain/models/sadaka.dart';
import 'content_region.dart';

class SadakaSection extends StatelessWidget {
  const SadakaSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ContentRegion<Sadaka>(
      builder: (context, data) => ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg + 2),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: AppRadius.card,
            ),
            child: Text(
              data.verse,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: AppText.uthmaniFont, fontSize: 20, height: 2),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'صدقة جارية على روح',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final name in data.names)
                Chip(
                  label: Text(name, style: const TextStyle(fontSize: 14)),
                  shape: const StadiumBorder(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
