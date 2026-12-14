import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/sebha_stats.dart';
import '../widgets/stat_tile.dart';

class StatsSection extends StatelessWidget {
  const StatsSection({super.key, required this.stats});

  final SebhaStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(child: StatTile(label: 'النهارده', value: stats.today)),
        Expanded(child: StatTile(label: 'الدورات', value: stats.rounds)),
        Expanded(child: StatTile(label: 'الإجمالي', value: stats.total)),
      ],
    );
  }
}
