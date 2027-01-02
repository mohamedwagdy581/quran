import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_time.dart';
import '../../../../core/widgets/settings_action.dart';
import '../cubit/prayer_home_cubit.dart';
import '../sections/next_prayer_card.dart';
import '../sections/prayer_tools_grid.dart';
import '../sections/today_times_section.dart';

class PrayerHomePage extends StatelessWidget {
  const PrayerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrayerHomeCubit(
        AppDI.prayerRepo,
        AppDI.prayerAlerts,
        scheduler: AppDI.adhanScheduler,
      )..load(),
      child: const _PrayerHomeView(),
    );
  }
}

class _PrayerHomeView extends StatelessWidget {
  const _PrayerHomeView();

  Future<void> _activate(BuildContext context) async {
    final ok = await context.read<PrayerHomeCubit>().activate(
      AppDI.adhanScheduler.requestPermission,
    );
    if (!context.mounted) return;
    AppSnackbar.show(
      context,
      ok
          ? 'فُعّلت تنبيهات الأذان ✓'
          : 'إشعارات التطبيق متوقفة. فعّلها من إعدادات الهاتف',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerHomeCubit>();
    final s = context.watch<PrayerHomeCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الصلاة'),
        actions: const [SettingsAction()],
      ),
      body: s.now == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (s.location == null)
                  _NoLocation(
                    onPick: () async {
                      await context.push(AppRoutes.prayerLocation);
                      cubit.load();
                    },
                  )
                else ...[
                  NextPrayerCard(
                    state: s,
                    onLocationChanged: cubit.load,
                  ),
                  if (!s.adhan.active) ...[
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      margin: EdgeInsets.zero,
                      color: scheme.tertiaryContainer,
                      child: ListTile(
                        leading: Icon(
                          Icons.notifications_none,
                          color: scheme.tertiary,
                        ),
                        title: const Text(
                          'تفعيل تنبيه الأذان',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'ننبّهك في مواقيت الصلاة حتى والتطبيق مغلق',
                        ),
                        trailing: FilledButton(
                          onPressed: () => _activate(context),
                          child: const Text('تفعيل'),
                        ),
                      ),
                    ),
                  ] else if (!s.exact) ...[
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      margin: EdgeInsets.zero,
                      color: scheme.errorContainer,
                      child: ListTile(
                        leading: Icon(Icons.alarm_off, color: scheme.error),
                        title: const Text(
                          'قد يتأخر الأذان',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'قد يؤخّر الهاتف التنبيه حتى ساعة. اسمح بالمنبّهات الدقيقة ليصلك في وقته.',
                        ),
                        trailing: FilledButton(
                          onPressed: cubit.allowExact,
                          child: const Text('السماح'),
                        ),
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: AppSpacing.md),
                PrayerToolsGrid(onReturn: cubit.load),
                if (s.today != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'مواقيت اليوم · ${ArabicTime.dayMonth(s.now!)}',
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TodayTimesSection(
                    state: s,
                    onBell: (p) => s.adhan.active
                        ? cubit.toggleBell(p)
                        : _activate(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'طريقة الحساب: ${s.calc.method.label} · يمكن تغييرها من إعدادات الأذان',
                    style: muted,
                  ),
                ],
              ],
            ),
    );
  }
}

class _NoLocation extends StatelessWidget {
  const _NoLocation({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          spacing: AppSpacing.md,
          children: [
            Icon(Icons.location_on_outlined, size: 40, color: scheme.primary),
            const Text(
              'نحتاج إلى معرفة موقعك',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              'لحساب مواقيت الصلاة واتجاه القبلة بدقة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.my_location),
              label: const Text('تحديد الموقع'),
            ),
          ],
        ),
      ),
    );
  }
}
