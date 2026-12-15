import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_text.dart';
import '../../domain/hijri_month.dart';

/// One calendar day: Hijri number, small Gregorian number, Mon/Thu dot.
class HijriDayCellView extends StatelessWidget {
  const HijriDayCellView({super.key, required this.cell, this.onTap});

  final HijriDayCell cell;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color? bg, Color fg) = cell.isToday
        ? (scheme.primary, scheme.onPrimary)
        : cell.isWhiteDay
            ? (scheme.tertiaryContainer, scheme.onTertiaryContainer)
            : (null, scheme.onSurface);

    return Material(
      color: bg ?? Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(ArabicText.digits(cell.day), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: fg)),
            Text(ArabicText.digits(cell.gregorian.day),
                style: TextStyle(fontSize: 9, color: fg.withValues(alpha: 0.7))),
            const SizedBox(height: 2),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: cell.isMondayOrThursday ? (cell.isToday ? scheme.onPrimary : scheme.primary) : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
