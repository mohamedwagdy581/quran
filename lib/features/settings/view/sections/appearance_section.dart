import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import 'settings_card.dart';

class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select((AppSettingsCubit c) => c.state.themeMode);
    return SettingsCard(
      title: 'المظهر',
      children: [
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
            ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
            ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
          ],
          selected: {mode},
          onSelectionChanged: (s) => context.read<AppSettingsCubit>().setThemeMode(s.first),
        ),
      ],
    );
  }
}
