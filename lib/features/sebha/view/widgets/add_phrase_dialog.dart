import 'package:material_ui/material_ui.dart';

/// Asks for a custom dhikr. Pops with the trimmed text, or null on cancel.
class AddPhraseDialog extends StatefulWidget {
  const AddPhraseDialog({super.key, required this.validate, required this.maxLength});

  /// Returns an error message or null when the text is valid.
  final String? Function(String text) validate;
  final int maxLength;

  static Future<String?> show(
    BuildContext context, {
    required String? Function(String text) validate,
    required int maxLength,
  }) =>
      showDialog<String>(
        context: context,
        builder: (_) => AddPhraseDialog(validate: validate, maxLength: maxLength),
      );

  @override
  State<AddPhraseDialog> createState() => _AddPhraseDialogState();
}

class _AddPhraseDialogState extends State<AddPhraseDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final error = widget.validate(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ذكر من عندك'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        decoration: InputDecoration(
          hintText: 'مثلاً: سبحان الله العظيم',
          errorText: _error,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
        FilledButton(onPressed: _submit, child: const Text('إضافة')),
      ],
    );
  }
}
