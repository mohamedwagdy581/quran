import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  static const sm = Radius.circular(8);
  static const md = Radius.circular(12);
  static const lg = Radius.circular(20);

  static const card = BorderRadius.all(md);
  static const sheet = BorderRadius.vertical(top: lg);
}
