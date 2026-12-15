import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../azkar_paths.dart';
import '../cubit/azkar_home_cubit.dart';
import '../widgets/today_card.dart';
import 'section_heading.dart';

class TodayProgressSection extends StatelessWidget {
  const TodayProgressSection({super.key});

  @override
  Widget build(BuildContext context) {
    final today = context.select((AzkarHomeCubit c) => c.state.today);
    if (today.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const SectionHeading('تقدّمك النهارده'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm + 2,
            children: [
              for (final t in today)
                Expanded(
                  child: TodayCard(
                    title: t.title,
                    done: t.done,
                    total: t.total,
                    doneToday: t.doneToday,
                    onTap: () =>
                        openAndRefresh(context, AzkarPaths.category(t.id)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Opens [path] and refreshes today's progress when the user comes back.
Future<void> openAndRefresh(BuildContext context, String path) async {
  final cubit = context.read<AzkarHomeCubit>();
  await context.push(path);
  if (!cubit.isClosed) await cubit.load();
}
