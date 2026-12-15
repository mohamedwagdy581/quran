import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_radius.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/asmaa_allah.dart';
import '../widgets/name_card.dart';
import 'content_region.dart';

class AsmaaAllahSection extends StatelessWidget {
  const AsmaaAllahSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ContentRegion<AsmaaAllah>(
      builder: (context, data) {
        final names = data.names;
        final rows = (names.length / 2).ceil();
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: rows + 1,
          separatorBuilder: (_, i) =>
              SizedBox(height: i == 0 ? AppSpacing.md : AppSpacing.sm + 2),
          itemBuilder: (context, i) {
            if (i == 0) {
              return Container(
                padding: const EdgeInsets.all(AppSpacing.md + 2),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: AppRadius.card,
                ),
                child: Text(
                  data.intro,
                  style: const TextStyle(fontSize: 13, height: 1.9),
                ),
              );
            }
            final first = (i - 1) * 2;
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.sm + 2,
                children: [
                  for (final n in names.skip(first).take(2))
                    Expanded(
                      child: NameCard(name: n.name, meaning: n.meaning),
                    ),
                  if (first + 1 >= names.length) const Spacer(),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
