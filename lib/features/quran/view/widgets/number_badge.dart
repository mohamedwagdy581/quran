import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/arabic_text.dart';

/// Round gold-outlined number, as in the Mushaf index.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.number, {super.key, this.square = false});

  final int number;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: square ? scheme.primaryContainer : null,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(10) : null,
        border: square ? null : Border.all(color: scheme.tertiary, width: 1.5),
      ),
      child: Text(
        ArabicText.digits(number),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: square ? scheme.onPrimaryContainer : scheme.tertiary,
        ),
      ),
    );
  }
}
