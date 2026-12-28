import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../cubit/khatma_cubit.dart';

/// Small card on the Quran home: today's wird or an invitation to start.
class KhatmaHomeCard extends StatelessWidget {
  const KhatmaHomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => KhatmaCubit(AppDI.khatmaRepo)..load(),
      child: Builder(builder: (context) {
        final s = context.watch<KhatmaCubit>().state;
        final plan = s.plan;
        final scheme = Theme.of(context).colorScheme;
        final String title, subtitle;
        if (plan == null) {
          title = 'ابدأ ختمة';
          subtitle = 'اختار مدة ونقسملك المصحف أوراد يومية';
        } else {
          final day = plan.nextDay;
          final p = plan.pagesOf(day);
          title = 'ورد اليوم · صفحة ${ArabicText.digits(p.from)}–${ArabicText.digits(p.to)}';
          subtitle = 'ختمة ${ArabicText.digits(plan.days)} يوم · خلصت ${ArabicText.digits(plan.done.length)} من ${ArabicText.digits(plan.days)}';
        }
        return Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 2),
            leading: plan == null
                ? Icon(Icons.auto_stories_outlined, color: scheme.tertiary)
                : SizedBox.square(
                    dimension: 34,
                    child: CircularProgressIndicator(
                      value: plan.progress,
                      strokeWidth: 4,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final cubit = context.read<KhatmaCubit>();
              await context.push(AppRoutes.khatma);
              cubit.load();
            },
          ),
        );
      }),
    );
  }
}
