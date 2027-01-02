import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/surah.dart';

/// Framed surah title, followed by the basmala when the surah has one.
class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah, required this.basmala, required this.fontSize});

  final Surah surah;
  final String basmala;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: scheme.tertiary, width: 1.5),
          ),
          child: Column(
            children: [
              Text('سورة ${surah.nameAr}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              Text(
                '${surah.isMeccan ? 'مكية' : 'مدنية'} · ${ArabicText.count(surah.ayahCount, ArabicText.ayah)} · '
                'الجزء ${ArabicText.digits(surah.juz)} · صفحة ${ArabicText.digits(surah.startPage)}',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        if (surah.showsBasmala)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              basmala,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppText.quranFont, fontSize: fontSize, height: 1.9),
            ),
          ),
      ],
    );
  }
}
