import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../domain/hijri_date_service.dart';
import '../cubit/date_converter_cubit.dart';

/// Hijri ⇄ Gregorian converter (`/prayer/hijri/convert`).
class DateConverterPage extends StatelessWidget {
  const DateConverterPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => DateConverterCubit(), child: const DateConverterView());
}

/// The converter body; expects a [DateConverterCubit] above it.
class DateConverterView extends StatelessWidget {
  const DateConverterView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DateConverterCubit>();
    final s = context.watch<DateConverterCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final result = s.toHijri
        ? '${HijriDateService.weekdayName(s.gregorian)} ${s.hijri.formatted}'
        : HijriDateService.formatGregorian(s.gregorian);
    return Scaffold(
      appBar: AppBar(title: const Text('محوّل التاريخ')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('ميلادي إلى هجري')),
              ButtonSegment(value: false, label: Text('هجري إلى ميلادي')),
            ],
            selected: {s.toHijri},
            onSelectionChanged: (v) => cubit.setDirection(v.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (s.toHijri)
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.calendar_month_outlined, color: scheme.primary),
                title: Text(HijriDateService.formatGregorian(s.gregorian)),
                subtitle: const Text('اضغط لاختيار يوم آخر'),
                trailing: const Icon(Icons.edit_calendar_outlined),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: s.gregorian,
                    firstDate: DateConverterCubit.firstDay,
                    lastDate: DateConverterCubit.lastDay,
                  );
                  if (d != null && context.mounted) cubit.setGregorian(d);
                },
              ),
            )
          else
            _HijriFields(date: s.hijri, onChanged: cubit.setHijri),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xl),
              decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(20)),
              child: Text(
                result,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.onPrimary, fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'حسب تقويم أم القرى · قد يختلف يومًا حسب رؤية الهلال',
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _HijriFields extends StatelessWidget {
  const _HijriFields({required this.date, required this.onChanged});

  final HijriDate date;
  final void Function(int year, int month, int day) onChanged;

  @override
  Widget build(BuildContext context) => Column(spacing: AppSpacing.md, children: [
        _field(
          'اليوم',
          date.day,
          [for (var d = 1; d <= HijriDateService.daysInMonth(date.year, date.month); d++) (d, ArabicText.digits(d))],
          (d) => onChanged(date.year, date.month, d),
        ),
        _field(
          'الشهر',
          date.month,
          [for (var m = 1; m <= 12; m++) (m, HijriDateService.monthName(m))],
          (m) => onChanged(date.year, m, date.day),
        ),
        _field(
          'السنة',
          date.year,
          [for (var y = HijriDateService.minYear; y <= HijriDateService.maxYear; y++) (y, '${ArabicText.digits(y)} هـ')],
          (y) => onChanged(y, date.month, date.day),
        ),
      ]);

  Widget _field(String label, int value, List<(int, String)> items, ValueChanged<int> onPick) => InputDecorator(
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: value,
            isExpanded: true,
            menuMaxHeight: 400,
            items: [for (final (v, text) in items) DropdownMenuItem(value: v, child: Text(text))],
            onChanged: (v) => v == null ? null : onPick(v),
          ),
        ),
      );
}
