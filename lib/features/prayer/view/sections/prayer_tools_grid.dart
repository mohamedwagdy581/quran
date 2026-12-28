import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';

/// Shortcuts to the screens people open most.
class PrayerToolsGrid extends StatelessWidget {
  const PrayerToolsGrid({super.key, required this.onReturn});

  /// Settings or location may change in the opened screen.
  final VoidCallback onReturn;

  static const _tools = [
    (Icons.explore_outlined, 'القبلة', AppRoutes.qibla),
    (Icons.mosque_outlined, 'أقرب مسجد', AppRoutes.mosques),
    (Icons.calendar_month_outlined, 'التقويم الهجري', AppRoutes.hijri),
    (Icons.nightlight_outlined, 'وضع رمضان', AppRoutes.ramadan),
    (Icons.calculate_outlined, 'حاسبة الزكاة', AppRoutes.zakat),
    (Icons.notifications_active_outlined, 'الأذان', AppRoutes.prayerSettings),
    (Icons.swap_horiz, 'محوّل التاريخ', AppRoutes.dateConverter),
    (Icons.event_available_outlined, 'تنبيهات الصيام', AppRoutes.seasonalAlerts),
    (Icons.download_outlined, 'تحميل التلاوات', AppRoutes.downloads),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.15,
      children: [
        for (final (icon, label, route) in _tools)
          Material(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                await context.push(route);
                onReturn();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.sm,
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(icon, color: scheme.onPrimaryContainer),
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
