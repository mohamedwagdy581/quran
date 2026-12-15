import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_time.dart';
import '../cubit/prayer_home_cubit.dart';

/// Green card: location, Hijri date, next prayer and countdown.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({
    super.key,
    required this.state,
    required this.hijri,
    required this.onLocationChanged,
  });

  final PrayerHomeState state;
  final String hijri;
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
              children: [
                InkWell(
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
                        Text(
                          state.location!.name,
                          style: soft.copyWith(
                            fontWeight: FontWeight.w700,
                            color: on,
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, size: 18, color: on),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Text(hijri, style: soft),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('الصلاة الجاية', style: soft.copyWith(fontSize: 14)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  next.prayer.labelOn(next.at),
                  style: TextStyle(
                    color: on,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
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
