import 'package:material_ui/material_ui.dart';

import '../../domain/models/tajweed.dart';

/// Our own tajweed colours, not those of any printed mushaf.
class TajweedColors {
  const TajweedColors._(this._colors);

  static TajweedColors forBrightness(Brightness b) => b == Brightness.dark ? dark : light;

  static const light = TajweedColors._({
    TajweedRule.ghunnah: Color(0xFF1666C5),
    TajweedRule.qalqalah: Color(0xFF1E7A2E),
    TajweedRule.madd2: Color(0xFFA86A00),
    TajweedRule.madd246: Color(0xFFCF5314),
    TajweedRule.madd45: Color(0xFF8B2FA8),
    TajweedRule.madd6: Color(0xFF4B1D8F),
    TajweedRule.silent: Color(0xFF7D7A71),
  });

  static const dark = TajweedColors._({
    TajweedRule.ghunnah: Color(0xFF7DB8FF),
    TajweedRule.qalqalah: Color(0xFF7BD483),
    TajweedRule.madd2: Color(0xFFE9B44C),
    TajweedRule.madd246: Color(0xFFFF9563),
    TajweedRule.madd45: Color(0xFFDA9BF0),
    TajweedRule.madd6: Color(0xFFB79CFF),
    TajweedRule.silent: Color(0xFF7F877E),
  });

  final Map<TajweedRule, Color> _colors;

  Color of(TajweedRule rule) => _colors[rule]!;
}
