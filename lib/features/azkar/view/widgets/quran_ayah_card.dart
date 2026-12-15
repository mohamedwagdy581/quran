import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/quran_dua.dart';

/// Quran text (HafsSmart) with its "سورة X · آية n" reference.
class QuranAyahCard extends StatelessWidget {
  const QuranAyahCard({
    super.key,
    required this.dua,
    required this.textStyle,
    this.onShare,
  });

  final QuranDua dua;
  final TextStyle textStyle;
  final VoidCallback? onShare;

  static String reference(QuranDua d) {
    final ayah = d.isRange
        ? 'الآيات ${ArabicText.digits(d.ayah)}–${ArabicText.digits(d.ayahTo)}'
        : 'آية ${ArabicText.digits(d.ayah)}';
    return 'سورة ${d.surahName} · $ayah';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(dua.text, style: textStyle, textAlign: TextAlign.justify),
            Row(
              children: [
                Expanded(
                  child: Text(
                    reference(dua),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.primary,
                    ),
                  ),
                ),
                if (onShare != null)
                  IconButton(
                    tooltip: 'مشاركة',
                    icon: const Icon(Icons.share_outlined, size: 20),
                    onPressed: onShare,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
