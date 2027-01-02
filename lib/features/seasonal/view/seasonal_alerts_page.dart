import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_di.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/ui/app_spacing.dart';
import '../../../core/ui/feedback/app_snackbar.dart';
import '../../../core/utils/arabic_text.dart';
import '../../reminders/view/reminders_section.dart';
import '../../settings/view/sections/settings_card.dart';
import '../domain/fasting_planner.dart';
import '../domain/ramadan_planner.dart';
import 'seasonal_cubit.dart';

/// Fasting and Ramadan reminders (`/settings/seasonal`).
class SeasonalAlertsPage extends StatelessWidget {
  const SeasonalAlertsPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => SeasonalCubit(AppDI.seasonalRepo, AppDI.prayerRepo, AppDI.prayerAlerts, AppDI.adhanScheduler),
        child: SeasonalAlertsView(isIOS: Platform.isIOS),
      );
}

class SeasonalAlertsView extends StatelessWidget {
  const SeasonalAlertsView({super.key, required this.isIOS});

  final bool isIOS;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SeasonalCubit>();
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('تنبيهات الصيام ورمضان')),
      body: BlocConsumer<SeasonalCubit, SeasonalState>(
        listenWhen: (a, b) => b.permissionDenied && !a.permissionDenied,
        listener: (context, _) =>
            AppSnackbar.show(context, 'إشعارات التطبيق متوقفة. فعّلها من إعدادات الهاتف'),
        builder: (context, s) {
          final settings = s.settings, r = settings.ramadan;
          final canRamadan = s.hasLocation;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              SettingsCard(title: 'الصيام', children: [
                for (final k in FastingKind.values)
                  _Toggle(
                    title: k.label,
                    subtitle: k.hint,
                    value: settings.fasting.contains(k),
                    onChanged: (v) => cubit.toggleFasting(k, v),
                  ),
                Semantics(container: true, child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule),
                  title: const Text('وقت التنبيه'),
                  subtitle: Text('${settings.hour >= 4 && settings.hour < 16 ? 'اليوم السابق' : 'الليلة السابقة'}، الساعة ${RemindersSection.time(settings.hour, settings.minute)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: settings.hour, minute: settings.minute),
                    );
                    if (t != null) await cubit.setTime(t.hour, t.minute);
                  },
                )),
                Text('لا تصلك تنبيهات صيام السنة في رمضان والعيدين وأيام التشريق.', style: muted),
              ]),
              const SizedBox(height: AppSpacing.md),
              SettingsCard(title: 'رمضان', children: [
                if (!s.hasLocation)
                  Semantics(container: true, child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.location_on_outlined, color: scheme.primary),
                    title: const Text('حدّد موقعك أولًا'),
                    subtitle: const Text('لحساب الفجر والمغرب والعشاء في مدينتك'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await context.push(AppRoutes.prayerLocation);
                      await cubit.load();
                    },
                  )),
                _Toggle(
                  title: 'السحور',
                  subtitle: 'قبل الفجر',
                  value: r.suhoorBefore != null,
                  onChanged: canRamadan ? (v) => cubit.setRamadan((r) => r.copyWith(suhoorBefore: () => v ? 60 : null), on: v) : null,
                ),
                if (r.suhoorBefore != null) ...[
                  _Minutes(
                    choices: RamadanAlertSettings.suhoorChoices,
                    value: r.suhoorBefore!,
                    onPick: canRamadan ? (m) => cubit.setRamadan((r) => r.copyWith(suhoorBefore: () => m)) : null,
                  ),
                  Text('هذا إشعار عادي وليس منبّهًا. إن كان نومك ثقيلًا، فاضبط منبّه الهاتف أيضًا.', style: muted),
                ],
                _Toggle(
                  title: 'الإفطار',
                  subtitle: 'قبل المغرب',
                  value: r.iftarBefore != null,
                  onChanged: canRamadan ? (v) => cubit.setRamadan((r) => r.copyWith(iftarBefore: () => v ? 15 : null), on: v) : null,
                ),
                if (r.iftarBefore != null)
                  _Minutes(
                    choices: RamadanAlertSettings.iftarChoices,
                    value: r.iftarBefore!,
                    onPick: canRamadan ? (m) => cubit.setRamadan((r) => r.copyWith(iftarBefore: () => m)) : null,
                  ),
                _Toggle(
                  title: 'التراويح',
                  subtitle: 'بعد أذان العشاء',
                  value: r.taraweehAfter != null,
                  onChanged:
                      canRamadan ? (v) => cubit.setRamadan((r) => r.copyWith(taraweehAfter: () => v ? 10 : null), on: v) : null,
                ),
                if (r.taraweehAfter != null)
                  _Minutes(
                    choices: RamadanAlertSettings.taraweehChoices,
                    value: r.taraweehAfter!,
                    zeroLabel: 'مع الأذان',
                    onPick: canRamadan ? (m) => cubit.setRamadan((r) => r.copyWith(taraweehAfter: () => m)) : null,
                  ),
                _Toggle(
                  title: 'العشر الأواخر',
                  subtitle: 'الليالي الوتر، بعد العشاء بساعة',
                  value: r.lastTen,
                  onChanged: canRamadan ? (v) => cubit.setRamadan((r) => r.copyWith(lastTen: v), on: v) : null,
                ),
                if (!s.exact && r.anyOn) ...[
                  Text('قد تتأخر التنبيهات لأن المنبّهات الدقيقة غير مسموح بها على هاتفك.', style: muted),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(onPressed: cubit.allowExact, child: const Text('السماح بالمنبّهات الدقيقة')),
                  ),
                ],
              ]),
              const SizedBox(height: AppSpacing.md),
              Text(
                'التواريخ حسب تقويم أم القرى. إن اختلفت الرؤية في بلدك يومًا، فعدّلها من إعدادات الأذان والمواقيت.'
                '${isIOS ? '\nعلى iPhone: افتح التطبيق كل بضعة أيام لتتجدد التنبيهات.' : ''}',
                textAlign: TextAlign.center,
                style: muted,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title, subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      );
}

class _Minutes extends StatelessWidget {
  const _Minutes({required this.choices, required this.value, required this.onPick, this.zeroLabel = ''});

  final List<int> choices;
  final int value;
  final String zeroLabel;
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: AppSpacing.sm,
        children: [
          for (final m in choices)
            ChoiceChip(
              label: Text(m == 0 ? zeroLabel : '${ArabicText.digits(m)} د'),
              selected: m == value,
              onSelected: onPick == null ? null : (_) => onPick!(m),
            ),
        ],
      );
}
