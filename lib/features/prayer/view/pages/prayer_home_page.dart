import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_time.dart';
import '../../../../core/widgets/settings_action.dart';
import '../../../hijri/domain/hijri_date_service.dart';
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
          ? 'تنبيهات الأذان اشتغلت ✓'
          : 'الإشعارات مقفولة — افتحها من إعدادات الموبايل',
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
                    hijri: HijriDateService.today(
                      s.now!,
                      offset: s.calc.hijriOffset,
                    ).formatted,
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
                          'فعّل تنبيه الأذان',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'هننبهك في مواعيد الصلاة حتى لو التطبيق مقفول',
                        ),
                        trailing: FilledButton(
                          onPressed: () => _activate(context),
                          child: const Text('فعّل'),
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
                          'الأذان ممكن يتأخر',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: const Text(
                          'الموبايل ممكن يأخّر التنبيه لحد ساعة. اسمح بالمنبّهات الدقيقة عشان ييجي في معاده.',
                        ),
                        trailing: FilledButton(
                          onPressed: cubit.allowExact,
                          child: const Text('اسمح'),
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
                    'مواقيت النهارده · ${ArabicTime.dayMonth(s.now!)}',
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
                    'طريقة الحساب: ${s.calc.method.label} · تتغير من إعدادات الأذان',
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
              'محتاجين نعرف مكانك',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              'عشان نحسب مواعيد الصلاة واتجاه القبلة بالظبط.',
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.my_location),
              label: const Text('حدد موقعك'),
            ),
          ],
        ),
      ),
    );
  }
}
