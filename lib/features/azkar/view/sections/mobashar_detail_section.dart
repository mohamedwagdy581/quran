import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/mobashar.dart';
import 'content_region.dart';

class MobasharDetailSection extends StatelessWidget {
  const MobasharDetailSection({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = TextStyle(
      fontSize: 13,
      height: 1.7,
      color: scheme.onSurfaceVariant,
    );
    return ContentRegion<List<Mobashar>>(
      builder: (context, list) {
        if (index < 0 || index >= list.length) {
          return const AppDataRegion(
            loading: false,
            empty: true,
            child: SizedBox.shrink(),
          );
        }
        final m = list[index];
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Center(
              child: CircleAvatar(
                radius: 64,
                backgroundImage: AssetImage(m.image),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              m.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.6,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(m.life, textAlign: TextAlign.center, style: meta),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      m.bio,
                      style: const TextStyle(fontSize: 15, height: 1.9),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 18,
                          color: scheme.primary,
                        ),
                        Expanded(
                          child: Text(
                            'مكان الدفن: ${m.burialPlace}',
                            style: meta,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
