import 'package:material_ui/material_ui.dart';

/// Brand colours. Widgets should prefer `Theme.of(context).colorScheme`;
/// use these only where the brand needs an exact value.
abstract final class AppColors {
  static const primary = Color(0xFF38733B);
  static const primaryDark = Color(0xFF7FC88A);

  static const paper = Color(0xFFFDF7E6);
  static const paperAlt = Color(0xFFFDFBF0);
  static const mint = Color(0xFFDDFAEC);

  /// Gold accents: ayah numbers, frames, the ayah being recited.
  static const gold = Color(0xFF9A6B17);
  static const goldSoft = Color(0xFFF6E7C4);
  static const goldNight = Color(0xFFD9B061);
  static const goldSoftNight = Color(0xFF3A3020);

  static const nightBackground = Color(0xFF101A14);
  static const nightSurface = Color(0xFF17241B);
  static const nightSurfaceAlt = Color(0xFF1D2C22);
}
