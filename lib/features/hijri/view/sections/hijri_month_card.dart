import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/hijri_date_service.dart';
import '../../domain/hijri_month.dart';
import '../cubit/hijri_cubit.dart';
import '../widgets/hijri_day_cell_view.dart';

/// Month title with arrows, Saturday-first grid and legend.
class HijriMonthCard extends StatelessWidget {
  const HijriMonthCard({super.key, this.onDay, this.badge, this.legend});

  /// Tap on a day; by default its Gregorian date is shown.
  final void Function(HijriDayCell cell)? onDay;

  /// Small mark under a day, in place of the Monday/Thursday dot.
  final Widget? Function(HijriDayCell cell)? badge;

  /// In place of the white days and Monday/Thursday legend.
  final List<Widget>? legend;

  static const _weekdays = ['سبت', 'أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة'];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HijriCubit>();
    final s = context.watch<HijriCubit>().state;
    final month = s.month;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Row(children: [
              IconButton(
                tooltip: 'الشهر السابق',
                // chevron_* mirror in RTL: this shows ">" on the right.
                icon: const Icon(Icons.chevron_left),
                onPressed: s.canGoBack ? cubit.previousMonth : null,
              ),
              Expanded(
                child: Column(children: [
                  Text(month.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(month.gregorianSpan, style: muted),
                  if (!s.isCurrentMonth)
                    TextButton(onPressed: cubit.goToToday, child: const Text('العودة إلى الشهر الحالي')),
                ]),
              ),
              IconButton(
                tooltip: 'الشهر التالي',
                icon: const Icon(Icons.chevron_right),
                onPressed: s.canGoForward ? cubit.nextMonth : null,
              ),
            ]),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
              childAspectRatio: 0.8,
              children: [
                for (final d in _weekdays)
                  Center(child: Text(d, style: muted.copyWith(fontSize: 11))),
                for (var i = 0; i < month.leadingBlanks; i++) const SizedBox.shrink(),
                for (final cell in month.days)
                  HijriDayCellView(
                    cell: cell,
                    plain: badge != null,
                    badge: badge?.call(cell),
                    onTap: () => onDay != null ? onDay!(cell) : AppSnackbar.show(
                      context,
                      '${ArabicText.digits(cell.day)} ${HijriDateService.monthName(month.month)} = '
                      '${HijriDateService.formatGregorian(cell.gregorian)}',
                    ),
                  ),
              ],
            ),
            Wrap(spacing: AppSpacing.lg, runSpacing: AppSpacing.xs, children: legend ?? [
              Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(color: scheme.tertiaryContainer, borderRadius: BorderRadius.circular(4)),
                ),
                Text('الأيام البيض (١٣–١٥)', style: muted),
              ]),
              Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
                ),
                Text('صيام الاثنين والخميس', style: muted),
              ]),
            ]),
          ],
        ),
      ),
    );
  }
}
