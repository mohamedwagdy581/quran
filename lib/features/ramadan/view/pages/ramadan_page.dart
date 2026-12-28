import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../../../core/ui/feedback/app_snackbar.dart';
import '../../../../core/utils/arabic_text.dart';
import '../../../../core/utils/arabic_time.dart';
import '../../data/hijri_ramadan_calendar.dart';
import '../../domain/imsakiya.dart';
import '../cubit/ramadan_cubit.dart';

class RamadanPage extends StatelessWidget {
  const RamadanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RamadanCubit(AppDI.prayerRepo, HijriRamadanCalendar(AppDI.prayerRepo), AppDI.khatmaRepo)..watch(),
      child: const RamadanView(),
    );
  }
}

class RamadanView extends StatelessWidget {
  const RamadanView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RamadanCubit>();
    final s = context.watch<RamadanCubit>().state;
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    if (!s.loaded) return const Scaffold();
    final next = s.nextEvent;

    return Scaffold(
      appBar: AppBar(title: const Text('وضع رمضان')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Header: countdown to imsak/iftar, or days until Ramadan.
          Material(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: DefaultTextStyle(
                style: TextStyle(color: scheme.onPrimary),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: AppSpacing.xs, children: [
                  Text('رمضان ${ArabicText.digits(s.hYear)} هـ', style: const TextStyle(fontSize: 14)),
                  if (s.inRamadan && s.today != null) ...[
                    Text('اليوم ${ArabicText.digits(s.today!.day)} من رمضان',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    if (next != null)
                      Text('${next.label} ${ArabicTime.clock(next.at)} · ${ArabicTime.left(next.at.difference(s.now!))}',
                          style: const TextStyle(fontSize: 15)),
                  ] else ...[
                    Text(s.daysToGo == 0 ? 'رمضان بكرة إن شاء الله' : 'باقي ${ArabicText.digits(s.daysToGo)} يوم على رمضان',
                        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                    Text('أول يوم تقريباً ${s.days.isEmpty ? '' : ArabicTime.dayMonth(s.days.first.date)}',
                        style: const TextStyle(fontSize: 14)),
                  ],
                ]),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.menu_book_outlined, color: scheme.primary),
              title: Text(s.hasKhatma ? 'ختمتك شغالة' : 'ختمة رمضان', style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(s.hasKhatma ? 'كمّل وردك من صفحة الختمة' : 'جزء كل يوم وتختم مع آخر الشهر'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                if (!s.hasKhatma) {
                  await cubit.startKhatma();
                  if (context.mounted) AppSnackbar.show(context, 'ختمة رمضان اتعملت ✓');
                }
                if (context.mounted) context.push(AppRoutes.khatma);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.notifications_active_outlined, color: scheme.primary),
              title: const Text('تنبيهات رمضان', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('السحور والإفطار والتراويح والعشر الأواخر'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.seasonalAlerts),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('الإمساكية', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          if (!s.hasLocation)
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('حدد موقعك عشان نطلعلك الإمساكية'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  await context.push(AppRoutes.prayerLocation);
                  cubit.load();
                },
              ),
            )
          else
            _ImsakiyaTable(days: s.days, todayIndex: s.todayIndex),
          const SizedBox(height: AppSpacing.sm),
          Text('الإمساك قبل الفجر بـ ${ArabicText.digits(Imsakiya.imsakBefore.inMinutes)} دقايق احتياطاً · '
              'أول الشهر تقريبي وبيتأكد برؤية الهلال', style: muted),
          const SizedBox(height: AppSpacing.xl),
          Text('أدعية', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
          const SizedBox(height: AppSpacing.sm),
          for (final d in RamadanDuas.all)
            Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onLongPress: () {
                  Clipboard.setData(ClipboardData(text: d.text));
                  AppSnackbar.show(context, 'اتنسخ ✓');
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: AppSpacing.xs, children: [
                    Text(d.title, style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                    Text(d.text, style: const TextStyle(fontSize: 18, height: 1.7)),
                    Text(d.source, style: muted),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImsakiyaTable extends StatelessWidget {
  const _ImsakiyaTable({required this.days, required this.todayIndex});

  final List<ImsakiyaDay> days;
  final int? todayIndex;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const head = TextStyle(fontWeight: FontWeight.w700, fontSize: 13);
    Widget row(List<String> cells, {TextStyle? style, Color? color}) => Container(
          color: color,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
          child: Row(children: [
            for (final (i, c) in cells.indexed)
              Expanded(flex: i == 1 ? 3 : 2, child: Text(c, style: style, textAlign: i == 1 ? TextAlign.start : TextAlign.center)),
          ]),
        );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        row(['اليوم', 'التاريخ', 'إمساك', 'فجر', 'مغرب'], style: head, color: scheme.surfaceContainerHigh),
        for (final (i, d) in days.indexed)
          row(
            [
              ArabicText.digits(d.day),
              ArabicTime.dayMonth(d.date),
              ArabicTime.clock(d.imsak).split(' ').first,
              ArabicTime.clock(d.fajr).split(' ').first,
              ArabicTime.clock(d.maghrib).split(' ').first,
            ],
            style: TextStyle(fontSize: 13, fontWeight: i == todayIndex ? FontWeight.w800 : null),
            color: i == todayIndex ? scheme.primaryContainer : (i.isOdd ? scheme.surfaceContainerLowest : null),
          ),
      ]),
    );
  }
}
