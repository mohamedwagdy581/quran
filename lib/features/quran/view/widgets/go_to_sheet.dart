import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/models/juz.dart';
import '../../domain/repos/quran_repo.dart';

/// Asks for a Mushaf page number or a juz to open.
class GoToSheet extends StatefulWidget {
  const GoToSheet({super.key, required this.onPage, required this.onJuz});

  final ValueChanged<int> onPage;
  final ValueChanged<Juz> onJuz;

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<int> onPage,
    required ValueChanged<Juz> onJuz,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => GoToSheet(onPage: onPage, onJuz: onJuz),
      );

  @override
  State<GoToSheet> createState() => _GoToSheetState();
}

class _GoToSheetState extends State<GoToSheet> {
  final _page = TextEditingController();
  late final _juz = AppDI.quranRepo.getJuzList();
  String? _error;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _openPage() {
    final page = ArabicText.parseInt(_page.text);
    if (page == null || page < 1 || page > QuranRepo.pageCount) {
      setState(() => _error = 'اكتب رقمًا من ١ إلى ${ArabicText.digits(QuranRepo.pageCount)}');
      return;
    }
    Navigator.pop(context);
    widget.onPage(page);
  }

  @override
  Widget build(BuildContext context) {
    final titles = Theme.of(context).textTheme.titleMedium;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom, //
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text('الانتقال إلى صفحة', style: titles),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: TextField(
                  controller: _page,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.go,
                  decoration: InputDecoration(
                    labelText: 'رقم الصفحة',
                    helperText: 'من ١ إلى ${ArabicText.digits(QuranRepo.pageCount)}',
                    errorText: _error,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  onSubmitted: (_) => _openPage(),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(80, 56)),
                onPressed: _openPage,
                child: const Text('فتح'),
              ),
            ],
          ),
          Text('أو إلى جزء', style: titles),
          FutureBuilder(
            future: _juz,
            builder: (context, snap) => Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final j in snap.data ?? const <Juz>[])
                  Semantics(
                    label: 'الجزء ${ArabicText.digits(j.number)}',
                    button: true,
                    excludeSemantics: true,
                    child: ActionChip(
                      label: SizedBox(width: 24, child: Text(ArabicText.digits(j.number), textAlign: TextAlign.center)),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onJuz(j);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
