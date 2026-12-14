import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/app_text.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/sebha_phrase.dart';

/// Compact selectable card of one dhikr in the phrases grid.
class PhraseCard extends StatelessWidget {
  const PhraseCard({
    super.key,
    required this.phrase,
    required this.todayCount,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final SebhaPhrase phrase;
  final int todayCount;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = selected ? cs.onPrimary : cs.onSurface;
    final sub = selected ? cs.onPrimary.withValues(alpha: 0.85) : cs.onSurfaceVariant;

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? cs.primary : cs.surface,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: selected ? cs.primary : cs.outlineVariant, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 54),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  Text(
                    phrase.text,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppText.uthmaniFont,
                      fontSize: phrase.text.length > 14 ? 16 : 19,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                      color: fg,
                    ),
                  ),
                  Text(
                    todayCount > 0 ? 'اليوم: ${ArabicText.digits(todayCount)}' : 'اضغط للاختيار',
                    style: TextStyle(fontSize: 12, color: sub),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
