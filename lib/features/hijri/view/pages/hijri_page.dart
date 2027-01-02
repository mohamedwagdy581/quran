import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../cubit/hijri_cubit.dart';
import '../sections/hijri_month_card.dart';
import '../sections/hijri_occasions_section.dart';

/// Hijri calendar screen (`/prayer/hijri`).
class HijriPage extends StatelessWidget {
  const HijriPage({super.key});

  @override
  Widget build(BuildContext context) {
    final offset = AppDI.prayerRepo.calc.hijriOffset;
    return BlocProvider(create: (_) => HijriCubit(offset: offset), child: const HijriView());
  }
}

/// The calendar screen body; expects a [HijriCubit] above it.
class HijriView extends StatelessWidget {
  const HijriView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final today = context.select((HijriCubit c) => c.state.today);
    return Scaffold(
      appBar: AppBar(title: const Text('التقويم الهجري')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('اليوم ${today.formatted}',
              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: AppSpacing.md),
          const HijriMonthCard(),
          const SizedBox(height: AppSpacing.xl),
          Text('المناسبات القادمة', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          const HijriOccasionsSection(),
          const SizedBox(height: AppSpacing.md),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.notifications_active_outlined, color: scheme.primary),
              title: const Text('تنبيهات الصيام ورمضان'),
              subtitle: const Text('الأيام البيض، عاشوراء، عرفة، والاثنين والخميس'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.seasonalAlerts),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.swap_horiz, color: scheme.primary),
              title: const Text('محوّل التاريخ'),
              subtitle: const Text('من الميلادي إلى الهجري والعكس'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.dateConverter),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'التواريخ تقريبية وقد تختلف يومًا حسب رؤية الهلال · يمكنك تعديلها من إعدادات الصلاة',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
