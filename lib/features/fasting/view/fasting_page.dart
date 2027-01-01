import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_di.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/ui/app_spacing.dart';
import '../../../core/ui/feedback/app_snackbar.dart';
import '../../../core/utils/arabic_text.dart';
import '../../hijri/domain/hijri_date_service.dart';
import '../../hijri/domain/hijri_month.dart';
import '../../hijri/view/cubit/hijri_cubit.dart';
import '../../hijri/view/sections/hijri_month_card.dart';
import '../domain/fasting_log.dart';
import 'fasting_cubit.dart';

/// Fasting log and days to make up (`/prayer/fasting`).
class FastingPage extends StatelessWidget {
  const FastingPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => FastingCubit(AppDI.fastingRepo)),
          BlocProvider(create: (_) => HijriCubit(offset: AppDI.prayerRepo.calc.hijriOffset)),
        ],
        child: const FastingView(),
      );
}

/// The page body; expects a [FastingCubit] and a [HijriCubit] above it.
class FastingView extends StatelessWidget {
  const FastingView({super.key});

  static IconData iconOf(FastMark m) => switch (m) {
        FastMark.fasted => Icons.check_circle,
        FastMark.missed => Icons.remove_circle,
        FastMark.qada => Icons.published_with_changes,
      };

  static Color colorOf(FastMark m, ColorScheme s) => switch (m) {
        FastMark.fasted => s.primary,
        FastMark.missed => s.error,
        FastMark.qada => s.tertiary,
      };

  static String owedLabel(int n) => switch (n) {
        0 => 'مفيش عليك أيام قضاء',
        1 => 'عليك يوم واحد',
        2 => 'عليك يومين',
        <= 10 => 'عليك ${ArabicText.digits(n)} أيام',
        _ => 'عليك ${ArabicText.digits(n)} يوم',
      };

  Future<void> _pick(BuildContext context, HijriDayCell cell) async {
    final cubit = context.read<FastingCubit>();
    if (!cubit.canMark(cell.gregorian)) {
      AppSnackbar.show(context, 'اليوم ده لسه ما جاش');
      return;
    }
    final log = cubit.state;
    final current = log.on(cell.gregorian);
    final month = context.read<HijriCubit>().state.month.month;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) {
        final scheme = Theme.of(sheet).colorScheme;
        void set(FastMark? m) {
          cubit.mark(cell.gregorian, m);
          Navigator.pop(sheet);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${ArabicText.digits(cell.day)} ${HijriDateService.monthName(month)}',
                  style: Theme.of(sheet).textTheme.titleLarge),
              Text(HijriDateService.formatGregorian(cell.gregorian), style: TextStyle(color: scheme.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.sm),
              for (final m in FastMark.values)
                ListTile(
                  leading: Icon(iconOf(m), color: colorOf(m, scheme)),
                  title: Text(m.label),
                  subtitle: m == FastMark.qada && log.owed == 0 && current != m ? const Text('مفيش عليك أيام') : null,
                  // Nothing to take a made-up day from.
                  enabled: m != FastMark.qada || current == m || log.owed > 0,
                  selected: current == m,
                  trailing: current == m ? const Icon(Icons.check) : null,
                  onTap: () => set(m),
                ),
              if (current != null)
                ListTile(leading: const Icon(Icons.backspace_outlined), title: const Text('امسح العلامة'), onTap: () => set(null)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editOlder(BuildContext context) async {
    final cubit = context.read<FastingCubit>();
    final days = await showDialog<int>(context: context, builder: (_) => _OlderDialog(cubit.state.older));
    if (days != null) await cubit.setOlder(days);
  }

  @override
  Widget build(BuildContext context) {
    final log = context.watch<FastingCubit>().state;
    final month = context.watch<HijriCubit>().state.month;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 12);
    final fasted = [
      for (final d in month.days)
        if (log.on(d.gregorian) case FastMark.fasted || FastMark.qada) d,
    ].length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الصيام والقضاء'),
        actions: [
          IconButton(
            tooltip: 'تنبيهات الصيام ورمضان',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () => context.push(AppRoutes.seasonalAlerts),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: scheme.primaryContainer,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Text(
                    owedLabel(log.owed),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: scheme.onPrimaryContainer),
                  ),
                ),
                ListTile(
                  title: const Text('أيام قديمة'),
                  subtitle: Text(log.older == 0
                      ? 'عليك أيام من قبل كده؟ ضيفها هنا'
                      : '${ArabicText.digits(log.older)} من قبل ما تبدأ السجل'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _editOlder(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HijriMonthCard(
            onDay: (cell) => _pick(context, cell),
            badge: (cell) => switch (log.on(cell.gregorian)) {
              final m? => Icon(iconOf(m), size: 14, color: colorOf(m, scheme), semanticLabel: m.label),
              null => null,
            },
            legend: [
              for (final m in FastMark.values)
                Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.xs, children: [
                  Icon(iconOf(m), size: 14, color: colorOf(m, scheme)),
                  Text(m.label, style: muted),
                ]),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (fasted > 0)
            Text('صمت ${ArabicText.digits(fasted)} في ${HijriDateService.monthName(month.month)}',
                textAlign: TextAlign.center, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600)),
          Text(
            'اضغط على أي يوم وعلّم عليه. السجل على موبايلك بس، والتطبيق بيعدّ اللي بتكتبه ومش بيفتي.',
            textAlign: TextAlign.center,
            style: muted,
          ),
        ],
      ),
    );
  }
}

class _OlderDialog extends StatefulWidget {
  const _OlderDialog(this.days);

  final int days;

  @override
  State<_OlderDialog> createState() => _OlderDialogState();
}

class _OlderDialogState extends State<_OlderDialog> {
  static const _max = 9999;
  late final _text = TextEditingController(text: widget.days == 0 ? '' : ArabicText.digits(widget.days));
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final n = _text.text.trim().isEmpty ? 0 : ArabicText.parseInt(_text.text);
    if (n == null || n < 0 || n > _max) {
      setState(() => _error = 'اكتب رقم من ٠ لـ ${ArabicText.digits(_max)}');
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('أيام قضاء قديمة'),
        content: TextField(
          controller: _text,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'عدد الأيام', errorText: _error, border: const OutlineInputBorder()),
          onSubmitted: (_) => _save(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: _save, child: const Text('احفظ')),
        ],
      );
}
