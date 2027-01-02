import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import 'settings_card.dart';

class QuranFontSection extends StatelessWidget {
  const QuranFontSection({super.key});

  static const _step = 2.0;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppSettingsCubit>();
    final size = context.select((AppSettingsCubit c) => c.state.quranFontSize);
    final scheme = Theme.of(context).colorScheme;
    void setSize(double v) => cubit.setQuranFontSize(
          v.clamp(AppSettingsState.minFontSize, AppSettingsState.maxFontSize),
        );

    return SettingsCard(
      title: 'حجم خط الآيات والأذكار',
      trailing: Text(
        ArabicText.digits(size.round()),
        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700, fontSize: 16),
      ),
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'تصغير الخط',
              onPressed: () => setSize(size - _step),
              icon: const Text('أ−'),
            ),
            Expanded(
              child: Slider(
                value: size,
                min: AppSettingsState.minFontSize,
                max: AppSettingsState.maxFontSize,
                divisions: (AppSettingsState.maxFontSize - AppSettingsState.minFontSize).round(),
                label: ArabicText.digits(size.round()),
                onChanged: setSize,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'تكبير الخط',
              onPressed: () => setSize(size + _step),
              icon: const Text('أ+'),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ ﴿٢﴾',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: AppText.uthmaniFont, fontSize: size, height: 2),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(onPressed: cubit.resetQuranFont, child: const Text('استعادة الحجم الافتراضي')),
        ),
      ],
    );
  }
}
