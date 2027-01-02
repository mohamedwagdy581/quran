import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../reminders/view/reminders_section.dart';
import '../cubit/wird_nudge_cubit.dart';

/// Switch and time of the evening reminder for an unread wird.
class WirdNudgeCard extends StatelessWidget {
  const WirdNudgeCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => WirdNudgeCubit(
          AppDI.khatmaRepo,
          AppDI.wirdNudges,
          requestPermission: AppDI.notifications.requestPermission,
          makeRoom: AppDI.prayerAlerts.refresh,
        ),
        child: const WirdNudgeTile(),
      );
}

/// The card itself; expects a [WirdNudgeCubit] above it.
class WirdNudgeTile extends StatelessWidget {
  const WirdNudgeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WirdNudgeCubit, WirdNudgeState>(
      listenWhen: (a, b) => b.permissionDenied && !a.permissionDenied,
      listener: (context, _) =>
          AppSnackbar.show(context, 'إشعارات التطبيق متوقفة. فعّلها من إعدادات الهاتف'),
      builder: (context, s) {
        final cubit = context.read<WirdNudgeCubit>();
        final n = s.nudge;
        return Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('ذكّرني إن لم أُكمل الورد', style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('لن يصلك تنبيه إذا أتممته'),
                value: n.enabled,
                onChanged: cubit.setEnabled,
              ),
              if (n.enabled)
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text('الساعة ${RemindersSection.time(n.hour, n.minute)}'),
                  trailing: const Text('تغيير'),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: n.hour, minute: n.minute),
                    );
                    if (t != null) await cubit.setTime(t.hour, t.minute);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
