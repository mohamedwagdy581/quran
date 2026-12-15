import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_data_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/settings_action.dart';
import '../../azkar_di.dart';
import '../cubit/azkar_home_cubit.dart';
import '../sections/azkar_tiles_section.dart';
import '../sections/reminder_row_section.dart';
import '../sections/today_progress_section.dart';
import '../sections/zikr_of_day_section.dart';

class AzkarHomePage extends StatelessWidget {
  const AzkarHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarHomeCubit(AzkarDI.repo)..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الأذكار'),
          actions: const [SettingsAction()],
        ),
        body: Builder(
          builder: (context) {
            final status = context.select((AzkarHomeCubit c) => c.state.status);
            final error = context.select((AzkarHomeCubit c) => c.state.error);
            return AppDataRegion(
              loading:
                  status == LoadStatus.loading || status == LoadStatus.initial,
              error: error,
              onRetry: context.read<AzkarHomeCubit>().load,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: const [
                  TodayProgressSection(),
                  SizedBox(height: AppSpacing.md),
                  ZikrOfDaySection(),
                  SizedBox(height: AppSpacing.md),
                  AzkarTilesSection(),
                  SizedBox(height: AppSpacing.md),
                  ReminderRowSection(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
