import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../settings/view/sections/settings_card.dart';
import '../../domain/models/adhan_settings.dart';
import '../../domain/models/calc_settings.dart';
import '../../domain/models/muezzin.dart';
import '../../domain/models/prayer.dart';
import '../cubit/prayer_settings_cubit.dart';
import '../widgets/muezzins_sheet.dart';

class PrayerSettingsPage extends StatelessWidget {
  const PrayerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PrayerSettingsCubit(
        AppDI.prayerRepo,
        AppDI.adhanScheduler,
        AppDI.prayerAlerts,
        AppDI.adhanSounds,
        AppDI.muezzinSounds,
      )..load(),
      child: const _PrayerSettingsView(),
    );
  }
}

class _PrayerSettingsView extends StatelessWidget {
  const _PrayerSettingsView();

  static String offsetLabel(int o) => switch (o) {
    0 => 'دون تعديل',
    > 0 => '+${ArabicText.digits(o)} ${o == 1 ? 'يوم' : 'يومين'}',
    _ => '−${ArabicText.digits(-o)} ${o == -1 ? 'يوم' : 'يومين'}',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerSettingsCubit>();
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    return BlocConsumer<PrayerSettingsCubit, PrayerSettingsState>(
      listenWhen: (a, b) =>
          (b.permissionDenied && !a.permissionDenied) ||
          (b.badFile && !a.badFile),
      listener: (context, s) => AppSnackbar.show(
        context,
        s.badFile
            ? 'تعذّر تشغيل هذا الملف. جرّب ملفًا آخر (MP3 مثلًا)'
            : 'إشعارات التطبيق متوقفة. فعّلها من إعدادات الهاتف',
      ),
      builder: (context, s) {
        final a = s.adhan;
        return Scaffold(
          appBar: AppBar(title: const Text('الأذان والمواقيت')),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              SettingsCard(
                title: 'تنبيهات الأذان',
                trailing: Switch(
                  value: a.active,
                  onChanged: (v) => cubit.setAdhan(a.copyWith(active: v)),
                ),
                children: [
                  if (!a.active)
                    Text(
                      'فعّلها لننبّهك في مواقيت الصلاة. سيُطلب منك إذن الإشعارات.',
                      style: muted,
                    ),
                  if (a.active) ...[
                    RadioGroup<AdhanMode>(
                      groupValue: a.effectiveMode,
                      onChanged: (v) => v == null ? null : cubit.setMode(v),
                      child: Column(
                        children: [
                          for (final m in AdhanMode.values.where(
                            (m) => m != AdhanMode.full || Muezzin.supported,
                          ))
                            RadioListTile<AdhanMode>(
                              contentPadding: EdgeInsets.zero,
                              value: m,
                              enabled:
                                  m != AdhanMode.custom || s.customSupported,
                              title: Text(m.label),
                              subtitle: Text(
                                m == AdhanMode.custom && !s.customSupported
                                    ? 'يتطلب Android 10 أو أحدث'
                                    : m == AdhanMode.custom && a.custom != null
                                    ? a.custom!.name
                                    : m.hint,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (a.effectiveMode == AdhanMode.full) ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.record_voice_over_outlined),
                        title: const Text('المؤذن'),
                        subtitle: Text(a.muezzin().name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => MuezzinsSheet.show(context, fajr: false),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.wb_twilight),
                        title: const Text('أذان الفجر'),
                        subtitle: Text(
                          a.fajrMuezzinId == null
                              ? 'نفس المؤذن'
                              : a.muezzin(fajr: true).name,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => MuezzinsSheet.show(context, fajr: true),
                      ),
                    ],
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: cubit.preview,
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('تجربة التنبيه'),
                        ),
                        if (a.mode == AdhanMode.custom)
                          OutlinedButton.icon(
                            onPressed: cubit.pickCustom,
                            icon: const Icon(Icons.audio_file_outlined),
                            label: const Text('تغيير الملف'),
                          ),
                      ],
                    ),
                    if (Platform.isIOS &&
                        a.effectiveMode == AdhanMode.custom)
                      Text(
                        'على iPhone يشغّل الإشعار أول ٣٠ ثانية فقط من الأذان (قيد من Apple).',
                        style: muted,
                      ),
                    const Divider(),
                    Text(
                      'تنبيه قبل الأذان',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final m in AdhanSettings.preAlertChoices)
                          ChoiceChip(
                            label: Text(
                              m == 0 ? 'لا' : '${ArabicText.digits(m)} د',
                            ),
                            selected: a.preAlertMinutes == m,
                            onSelected: (_) =>
                                cubit.setAdhan(a.copyWith(preAlertMinutes: m)),
                          ),
                      ],
                    ),
                    const Divider(),
                    for (final p in Prayer.values.where((p) => p.hasAdhan))
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(p.label),
                        value: a.perPrayer[p] ?? true,
                        onChanged: (v) => cubit.setAdhan(
                          a.copyWith(perPrayer: {...a.perPrayer, p: v}),
                        ),
                      ),
                    if (!s.exact)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'قد يتأخر الأذان بضع دقائق لأن المنبّهات الدقيقة غير مسموح بها على هاتفك.',
                            ),
                            TextButton(
                              onPressed: cubit.allowExact,
                              child: const Text('السماح بالمنبّهات الدقيقة'),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SettingsCard(
                title: 'طريقة الحساب',
                children: [
                  DropdownMenu<CalcMethod>(
                    expandedInsets: EdgeInsets.zero,
                    initialSelection: s.calc.method,
                    onSelected: (m) => m == null
                        ? null
                        : cubit.setCalc(s.calc.copyWith(method: m)),
                    dropdownMenuEntries: [
                      for (final m in CalcMethod.values)
                        DropdownMenuEntry(value: m, label: m.label),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('العصر على المذهب الحنفي'),
                    subtitle: const Text('يؤخّر وقت العصر قليلًا (ظل الشيء مثلاه)'),
                    value: s.calc.hanafiAsr,
                    onChanged: (v) =>
                        cubit.setCalc(s.calc.copyWith(hanafiAsr: v)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              SettingsCard(
                title: 'تعديل التاريخ الهجري',
                children: [
                  Text(
                    'إذا اختلف التاريخ يومًا عن رؤية الهلال في بلدك.',
                    style: muted,
                  ),
                  Row(
                    children: [
                      IconButton.outlined(
                        onPressed: s.calc.hijriOffset <= -2
                            ? null
                            : () => cubit.setCalc(
                                s.calc.copyWith(
                                  hijriOffset: s.calc.hijriOffset - 1,
                                ),
                              ),
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Text(
                          offsetLabel(s.calc.hijriOffset),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton.outlined(
                        onPressed: s.calc.hijriOffset >= 2
                            ? null
                            : () => cubit.setCalc(
                                s.calc.copyWith(
                                  hijriOffset: s.calc.hijriOffset + 1,
                                ),
                              ),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
