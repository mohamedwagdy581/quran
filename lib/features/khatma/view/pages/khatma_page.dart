import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/khatma_plan.dart';
import '../cubit/khatma_cubit.dart';
import '../sections/wird_nudge_card.dart';

class KhatmaPage extends StatelessWidget {
  const KhatmaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => KhatmaCubit(AppDI.khatmaRepo, onChanged: AppDI.wirdNudges.refresh)..load(), child: const _KhatmaView());
  }
}

class _KhatmaView extends StatelessWidget {
  const _KhatmaView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KhatmaCubit>();
    final s = context.watch<KhatmaCubit>().state;
    return BlocListener<KhatmaCubit, KhatmaState>(
      listenWhen: (a, b) => b.justFinished && !a.justFinished,
      listener: (context, _) => AppSnackbar.show(context, 'مبارك! ختمت القرآن 🎉 تقبّل الله منك'),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الختمة'),
          actions: [
            if (s.plan != null)
              IconButton(
                tooltip: 'ختمة جديدة',
                icon: const Icon(Icons.restart_alt),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('هل تبدأ ختمة جديدة؟'),
                      content: const Text('سيُحذف تقدّمك في الختمة الحالية.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا')),
                        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('نعم')),
                      ],
                    ),
                  );
                  if (ok ?? false) await cubit.reset();
                },
              ),
          ],
        ),
        body: s.plan == null ? _ChoosePlan(onPick: cubit.start, completed: s.completedCount) : _PlanView(state: s),
      ),
    );
  }
}

class _ChoosePlan extends StatelessWidget {
  const _ChoosePlan({required this.onPick, required this.completed});

  final void Function(int days) onPick;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text('في كم يوم تريد أن تختم؟', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Text('تُقسَّم صفحات المصحف الـ٦٠٤ على الأيام بالتساوي.', style: TextStyle(color: scheme.onSurfaceVariant)),
        if (completed > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          Text('عدد ختماتك السابقة: ${ArabicText.digits(completed)}، ما شاء الله.', style: TextStyle(color: scheme.primary)),
        ],
        const SizedBox(height: AppSpacing.lg),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 1.35,
          children: [
            for (final d in KhatmaPlan.choices)
              Material(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onPick(d),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(ArabicText.days(d),
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: scheme.primary)),
                      Text('نحو ${ArabicText.count((KhatmaPlan.totalPages / d).ceil(), ArabicText.page)} في اليوم',
                          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PlanView extends StatelessWidget {
  const _PlanView({required this.state});

  final KhatmaState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<KhatmaCubit>();
    final plan = state.plan!;
    final scheme = Theme.of(context).colorScheme;
    final day = plan.nextDay;
    final pages = plan.pagesOf(day);
    final behind = plan.behind(DateTime.now());
    final muted = TextStyle(color: scheme.onSurfaceVariant);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Row(
          spacing: AppSpacing.lg,
          children: [
            SizedBox.square(
              dimension: 96,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: plan.progress,
                    strokeWidth: 9,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
                Text('${ArabicText.digits((plan.progress * 100).round())}٪',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                Text('ختمة في ${ArabicText.days(plan.days)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                Text('أتممت ${ArabicText.digits(plan.done.length)} من ${ArabicText.digits(plan.days)}', style: muted),
                Text('🔥 أيام متتالية: ${ArabicText.digits(plan.streak)}', style: muted),
                if (behind > 1)
                  Text('أوراد فاتتك: ${ArabicText.digits(behind - 1)}. لا بأس، واصل', style: TextStyle(color: scheme.error)),
              ]),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        if (!plan.finished)
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppSpacing.sm, children: [
                Text('ورد اليوم ${ArabicText.digits(day)}', style: TextStyle(color: scheme.onPrimaryContainer)),
                Text('من صفحة ${ArabicText.digits(pages.from)} إلى ${ArabicText.digits(pages.to)}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer)),
                Row(spacing: AppSpacing.sm, children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.readPage(pages.from)),
                      icon: const Icon(Icons.menu_book),
                      label: const Text('اقرأ الورد'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => cubit.toggleDay(day),
                      icon: const Icon(Icons.check),
                      label: const Text('أتممته'),
                    ),
                  ),
                ]),
              ]),
            ),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text('الحمد لله، اكتملت الختمة 🎉\nيمكنك بدء ختمة جديدة من الأعلى.',
                  textAlign: TextAlign.center, style: TextStyle(color: scheme.primary, fontSize: 17)),
            ),
          ),
        if (!plan.finished) ...[const SizedBox(height: AppSpacing.sm), const WirdNudgeCard()],
        const SizedBox(height: AppSpacing.xl),
        Text('الأيام', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var d = 1; d <= plan.days; d++)
              Tooltip(
                message: 'صفحة ${ArabicText.digits(plan.pagesOf(d).from)}–${ArabicText.digits(plan.pagesOf(d).to)}',
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => cubit.toggleDay(d),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: plan.done.contains(d) ? scheme.primary : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: d == state.today ? Border.all(color: scheme.tertiary, width: 2) : null,
                    ),
                    child: Text(ArabicText.digits(d),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: plan.done.contains(d) ? scheme.onPrimary : scheme.onSurfaceVariant,
                        )),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text('اضغط على أي يوم لوضع العلامة أو إزالتها. اليوم الحالي محدَّد بإطار ذهبي.', style: muted.copyWith(fontSize: 12)),
      ],
    );
  }
}
