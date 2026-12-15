import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_di.dart';
import '../../../core/ui/feedback/app_snackbar.dart';
import '../../../core/utils/arabic_text.dart';
import '../../settings/view/sections/settings_card.dart';
import 'reminders_cubit.dart';

/// Settings card: daily wird and azkar reminders with their times.
class RemindersSection extends StatelessWidget {
  const RemindersSection({super.key});

  static String time(int h, int m) {
    final period = h < 12 ? 'ص' : 'م';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '${ArabicText.digits(h12)}:${ArabicText.digits(m).padLeft(2, '٠')} $period';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RemindersCubit(AppDI.remindersRepo, AppDI.reminderScheduler),
      child: BlocConsumer<RemindersCubit, RemindersState>(
        listenWhen: (a, b) => b.permissionDenied && !a.permissionDenied,
        listener: (context, _) =>
            AppSnackbar.show(context, 'الإشعارات مقفولة للتطبيق — افتحها من إعدادات الموبايل'),
        builder: (context, s) {
          final cubit = context.read<RemindersCubit>();
          return SettingsCard(
            title: 'التذكيرات',
            children: [
                for (final r in s.items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(r.kind.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: InkWell(
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
                        );
                        if (t != null) await cubit.setTime(r.kind, t.hour, t.minute);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text('${r.kind.weekdays.isEmpty ? 'كل يوم' : 'ليلة الاتنين والخميس'} الساعة ${time(r.hour, r.minute)} · غيّر',
                            style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                      ),
                    ),
                    trailing: Switch(value: r.enabled, onChanged: (v) => cubit.setEnabled(r.kind, v)),
                  ),
            ],
          );
        },
      ),
    );
  }
}
