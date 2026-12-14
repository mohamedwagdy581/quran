import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/juz.dart';
import 'number_badge.dart';

class JuzTile extends StatelessWidget {
  const JuzTile({super.key, required this.juz, required this.onTap});

  final Juz juz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListTile(
      onTap: onTap,
      leading: NumberBadge(juz.number, square: true),
      title: Text('الجزء ${ArabicText.digits(juz.number)}', style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        'سورة ${juz.surahName} · آية ${ArabicText.digits(juz.ayahNumber)} · ص ${ArabicText.digits(juz.page)}',
        style: TextStyle(color: muted),
      ),
      trailing: SizedBox(
        width: 110,
        child: Text(
          juz.openingText,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.end,
          style: TextStyle(color: muted, fontSize: 13),
        ),
      ),
    );
  }
}
