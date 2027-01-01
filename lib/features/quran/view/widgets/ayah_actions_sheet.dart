import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/ayah.dart';

/// One button of the ayah sheet.
class AyahAction {
  const AyahAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Bottom sheet shown when an ayah is tapped. Actions are supplied by the
/// reader so other features (audio, tafsir, sharing) can add theirs.
class AyahActionsSheet extends StatelessWidget {
  const AyahActionsSheet({super.key, required this.ayah, required this.surahName, required this.actions});

  final Ayah ayah;
  final String surahName;
  final List<AyahAction> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Text('سورة $surahName · آية ${ArabicText.digits(ayah.number)}',
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: SingleChildScrollView(
                child: Text(ayah.text, style: const TextStyle(fontFamily: AppText.quranFont, fontSize: 22, height: 1.9)),
              ),
            ),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.05,
              children: [
                for (final a in actions)
                  Material(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.of(context).pop();
                        a.onTap();
                      },
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 4,
                        children: [
                          Icon(a.icon, color: scheme.primary),
                          Text(a.label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
