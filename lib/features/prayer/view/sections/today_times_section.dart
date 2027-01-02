import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_time.dart';
import '../../domain/models/prayer.dart';
import '../cubit/prayer_home_cubit.dart';

/// Today's six times with the next one highlighted and a bell per prayer.
class TodayTimesSection extends StatelessWidget {
  const TodayTimesSection({
    super.key,
    required this.state,
    required this.onBell,
  });

  final PrayerHomeState state;
  final void Function(Prayer p) onBell;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = state.today!;
    final next = state.next!;
    final nextToday = next.at.day == today.date.day ? next.prayer : null;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final p in Prayer.values)
            Container(
              color: p == nextToday
                  ? scheme.primaryContainer.withValues(alpha: .6)
                  : null,
              padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          p.labelOn(today.date),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (p == nextToday)
                          Text(
                            'القادمة',
                            style: TextStyle(
                              color: scheme.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    ArabicTime.clock(today[p]),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: p.hasAdhan
                        ? IconButton(
                            tooltip: state.adhan.isOn(p)
                                ? 'إلغاء تنبيه ${p.label}'
                                : 'تنبيه ${p.label}',
                            onPressed: () => onBell(p),
                            icon: Icon(
                              state.adhan.isOn(p)
                                  ? Icons.notifications_active
                                  : Icons.notifications_off_outlined,
                              color: state.adhan.isOn(p)
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
