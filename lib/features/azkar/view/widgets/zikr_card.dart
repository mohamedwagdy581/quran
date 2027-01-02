import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';

/// Tappable zikr with its remaining-count chip; dims when finished.
class ZikrCard extends StatelessWidget {
  const ZikrCard({
    super.key,
    required this.text,
    required this.left,
    required this.count,
    required this.textStyle,
    required this.onTap,
  });

  final String text;
  final int left;
  final int count;
  final TextStyle textStyle;
  final VoidCallback onTap;

  bool get _done => left == 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: _done ? 0.6 : 1,
      child: Card(
        color: _done ? scheme.surfaceContainerHighest : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _done ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Text(text, style: textStyle),
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    _CounterChip(
                      label: _done
                          ? 'تم ✓'
                          : '${ArabicText.digits(left)} / ${ArabicText.digits(count)}',
                      done: _done,
                    ),
                    if (!_done)
                      Text(
                        'اضغط على الذكر للعدّ',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CounterChip extends StatelessWidget {
  const _CounterChip({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: done ? scheme.primaryContainer : scheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: done ? scheme.onPrimaryContainer : scheme.onPrimary,
        ),
      ),
    );
  }
}
