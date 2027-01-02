import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_spacing.dart';
import '../../../core/utils/arabic_text.dart';
import '../../quran/domain/models/surah.dart';
import '../../quran/view/cubit/reader_cubit.dart';
import 'hifz_cubit.dart';

/// Chooses the ayahs to recite, or a mistake to review.
class HifzSheet extends StatefulWidget {
  const HifzSheet({super.key, required this.surahs, required this.surah, required this.from, required this.to});

  final List<Surah> surahs;
  final int surah, from, to;

  static Future<void> show(BuildContext context, {required int surah, required int from, required int to}) {
    final cubit = context.read<HifzCubit>();
    final surahs = context.read<ReaderCubit>().state.surahs;
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: HifzSheet(surahs: surahs, surah: surah, from: from, to: to),
      ),
    );
  }

  @override
  State<HifzSheet> createState() => _HifzSheetState();
}

class _HifzSheetState extends State<HifzSheet> {
  late int _from = widget.from, _to = widget.to;

  Widget _picker(String label, int value, int first, ValueChanged<int> onChanged) => Expanded(
        child: DropdownButtonFormField<int>(
          key: ValueKey((label, first, value)),
          initialValue: value,
          menuMaxHeight: 320,
          isExpanded: true,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          items: [
            for (var n = first; n <= widget.surahs[widget.surah - 1].ayahCount; n++)
              DropdownMenuItem(value: n, child: Text(ArabicText.digits(n))),
          ],
          onChanged: (n) => setState(() => onChanged(n!)),
        ),
      );

  void _start(int surah, int from, int to) {
    context.read<HifzCubit>().start(surah, from: from, to: to);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HifzCubit>();
    final mistakes = context.watch<HifzCubit>().state.mistakes;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.md,
        children: [
          Text('اختبر حفظك', style: theme.textTheme.titleLarge),
          Text('سورة ${widget.surahs[widget.surah - 1].nameAr} · تُخفى الآيات وتظهر أثناء التسميع',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          Row(
            spacing: AppSpacing.md,
            children: [
              _picker('من آية', _from, 1, (n) {
                _from = n;
                if (_to < n) _to = n;
              }),
              _picker('إلى آية', _to, _from, (n) => _to = n),
            ],
          ),
          FilledButton.icon(
            onPressed: () => _start(widget.surah, _from, _to),
            icon: const Icon(Icons.visibility_off_outlined),
            label: const Text('ابدأ التسميع'),
          ),
          if (mistakes.isNotEmpty) ...[
            const Divider(),
            Text('آيات تحتاج إلى مراجعة', style: theme.textTheme.titleMedium),
            for (final m in mistakes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.flag, color: theme.colorScheme.error),
                title: Text('${widget.surahs[m.surah - 1].nameAr} · آية ${ArabicText.digits(m.ayah)}'),
                onTap: () => _start(m.surah, m.ayah, m.ayah),
                trailing: IconButton(
                  tooltip: 'حفظتها، أزلها',
                  icon: const Icon(Icons.check),
                  onPressed: () => cubit.removeMistake(m),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
