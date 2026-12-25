import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_text.dart';
import '../../domain/models/ayah.dart';

/// One ayah in verses mode.
class AyahTile extends StatelessWidget {
  const AyahTile({
    super.key,
    required this.ayah,
    required this.fontSize,
    required this.bookmarked,
    required this.highlighted,
    required this.playing,
    required this.onTap,
    this.translation,
  });

  final Ayah ayah;
  final double fontSize;
  final bool bookmarked;
  final bool highlighted;
  final bool playing;
  final VoidCallback onTap;

  /// Shown under the ayah.
  final Widget? translation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = playing
        ? scheme.tertiaryContainer
        : highlighted
            ? scheme.primaryContainer.withValues(alpha: .55)
            : Colors.transparent;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: playing ? BorderSide(color: scheme.tertiary, width: 1.5) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ayah.text,
                        textAlign: TextAlign.start,
                        style: TextStyle(fontFamily: AppText.quranFont, fontSize: fontSize, height: 1.9),
                      ),
                      ?translation,
                    ],
                  ),
                ),
                if (bookmarked)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, right: 6),
                    child: Icon(Icons.bookmark, size: 20, color: scheme.tertiary, semanticLabel: 'عليها علامة'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
