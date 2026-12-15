import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Labeled decimal input accepting Western and Arabic-Indic digits.
class ZakatNumberField extends StatelessWidget {
  const ZakatNumberField({
    super.key,
    required this.label,
    required this.onChanged,
    this.hint = '٠',
    this.suffix,
    this.decimal = true,
  });

  final String label;
  final String hint;
  final String? suffix;
  final bool decimal;
  final ValueChanged<String> onChanged;

  static final _allowed = FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹.,٫٬]'));
  static final _allowedInt = FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]'));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        TextField(
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: [decimal ? _allowed : _allowedInt],
          textInputAction: TextInputAction.next,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffix,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }
}
