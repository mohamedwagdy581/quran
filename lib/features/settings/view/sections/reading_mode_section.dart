import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import 'settings_card.dart';

class ReadingModeSection extends StatelessWidget {
  const ReadingModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mode = context.select((AppSettingsCubit c) => c.state.readingMode);
    final keepAwake = context.select((AppSettingsCubit c) => c.state.keepAwake);
    return SettingsCard(
      title: 'طريقة القراءة',
      children: [
        SegmentedButton<ReadingMode>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: ReadingMode.verses, label: Text('آية آية')),
            ButtonSegment(value: ReadingMode.mushaf, label: Text('صفحات المصحف')),
          ],
          selected: {mode},
          onSelectionChanged: (s) => context.read<AppSettingsCubit>().setReadingMode(s.first),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('الشاشة تفضل منوّرة'),
          subtitle: const Text('طول ما المصحف مفتوح قدامك'),
          value: keepAwake,
          onChanged: context.read<AppSettingsCubit>().setKeepAwake,
        ),
      ],
    );
  }
}
