import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_time.dart';
import '../../../hijri/domain/hijri_date_service.dart';
import '../cubit/prayer_home_cubit.dart';

/// Green card: location, date (Hijri or Gregorian), next prayer and countdown.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.state,
    required this.onLocationChanged,
  });

  final PrayerHomeState state;
  final VoidCallback onLocationChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final on = scheme.onPrimary;
    final soft = TextStyle(color: on.withValues(alpha: .88), fontSize: 13);
    final next = state.next!;
    return Material(
      color: scheme.primary,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () async {
                        await context.push(AppRoutes.prayerLocation);
                        onLocationChanged();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2,
                          children: [
                            Icon(Icons.place_outlined, size: 16, color: on),
                            Flexible(
                              child: Text(
                                state.location!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: soft.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: on,
                                ),
                              ),
                            ),
                            Icon(Icons.arrow_drop_down, size: 18, color: on),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _DateSwitch(state: state, style: soft),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('الصلاة الجاية', style: soft.copyWith(fontSize: 14)),
            // Drops the time to a second line when large text needs the room.
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Text(
                    next.prayer.labelOn(next.at),
                    style: TextStyle(
                      color: on,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    ArabicTime.clock(next.at),
                    style: TextStyle(
                      color: on,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              ArabicTime.left(state.left),
              style: TextStyle(color: on, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

/// The date; a tap switches between Hijri and Gregorian.
class _DateSwitch extends StatelessWidget {
  const _DateSwitch({required this.state, required this.style});

  final PrayerHomeState state;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final gregorian = context.select(
      (AppSettingsCubit c) => c.state.gregorianDate,
    );
    final text = gregorian
        ? HijriDateService.formatGregorian(state.now!, weekday: false)
        : HijriDateService.today(
            state.now!,
            offset: state.calc.hijriOffset,
          ).formatted;
    return Semantics(
      button: true,
      label:
          '$text، ${gregorian ? 'تغيير التاريخ لهجري' : 'تغيير التاريخ لميلادي'}',
      excludeSemantics: true,
      onTap: () => _switch(context, gregorian),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _switch(context, gregorian),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 2,
            children: [
              Flexible(child: Text(text, style: style)),
              Icon(Icons.swap_horiz, size: 16, color: style.color),
            ],
          ),
        ),
      ),
    );
  }

  static void _switch(BuildContext context, bool gregorian) =>
      context.read<AppSettingsCubit>().setGregorianDate(!gregorian);
}
