import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../domain/hijri_date_service.dart';
import '../cubit/hijri_cubit.dart';

/// "المناسبات القادمة": nearest occasions first with a days-left tag.
class HijriOccasionsSection extends StatelessWidget {
  const HijriOccasionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final occasions = context.select((HijriCubit c) => c.state.occasions);
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (var i = 0; i < occasions.length; i++) ...[
          if (i > 0) const Divider(height: 1),
          _OccasionRow(item: occasions[i], scheme: scheme),
        ],
      ]),
    );
  }
}

class _OccasionRow extends StatelessWidget {
  const _OccasionRow({required this.item, required this.scheme});

  final UpcomingOccasion item;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    final soon = item.daysLeft <= 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(spacing: AppSpacing.md, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
            Text(item.occasion.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text('${item.hijri.formatted} · ${HijriDateService.formatGregorian(item.gregorian)}', style: muted),
            if (item.occasion.note != null) Text(item.occasion.note!, style: muted),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs),
          decoration: BoxDecoration(
            color: soon ? scheme.primary : scheme.tertiaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            item.daysLeftLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: soon ? scheme.onPrimary : scheme.onTertiaryContainer,
            ),
          ),
        ),
      ]),
    );
  }
}
