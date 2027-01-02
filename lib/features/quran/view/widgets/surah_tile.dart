import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/surah.dart';
import 'number_badge.dart';

class SurahTile extends StatelessWidget {
  const SurahTile({super.key, required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      onTap: onTap,
      leading: NumberBadge(surah.number),
      title: Text(surah.nameAr, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
      subtitle: Text(
        '${surah.isMeccan ? 'مكية' : 'مدنية'} · ${ArabicText.count(surah.ayahCount, ArabicText.ayah)}',
        style: TextStyle(color: muted),
      ),
      trailing: Text('ص ${ArabicText.digits(surah.startPage)}', style: TextStyle(color: muted)),
    );
  }
}
