import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_text.dart';

/// The ayah-of-the-day picture shown by the native widget. Rendered to PNG
/// in Flutter because only Flutter has the Mushaf (Hafs Smart) font.
/// Transparent: the native widget draws the green card behind it.
class AyahWidgetImage extends StatelessWidget {
  const AyahWidgetImage({super.key, required this.text, required this.reference, required this.size});

  /// Glyph text for the Hafs Smart font.
  final String text;

  /// "سورة الرعد · آية ٢٨".
  final String reference;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox.fromSize(
        size: size,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'آية اليوم',
                style: TextStyle(color: Color(0xFFF6E7C4), fontSize: 13, fontWeight: FontWeight.w700),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: size.width - 28),
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: AppText.quranFont,
                          color: Colors.white,
                          fontSize: 22,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                reference,
                textAlign: TextAlign.left,
                style: const TextStyle(color: Color(0xFFF6E7C4), fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
