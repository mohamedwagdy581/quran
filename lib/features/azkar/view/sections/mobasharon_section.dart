import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../azkar_paths.dart';
import '../../domain/models/mobashar.dart';
import '../widgets/nav_row_card.dart';
import 'content_region.dart';

class MobasharonSection extends StatelessWidget {
  const MobasharonSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ContentRegion<List<Mobashar>>(
      builder: (context, list) => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
        itemBuilder: (context, i) {
          final m = list[i];
          return NavRowCard(
            leading: CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage(m.image),
            ),
            title: m.name,
            subtitle: m.life,
            onTap: () => context.push(AzkarPaths.mobashar(i)),
          );
        },
      ),
    );
  }
}
