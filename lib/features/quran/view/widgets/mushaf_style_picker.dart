import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/app_settings_cubit.dart';
import '../../../../core/settings/app_settings_state.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../domain/models/tajweed.dart';
import 'tajweed_colors.dart';

/// Cards to choose how a mushaf page looks. Used in Settings and in the reader.
class MushafStylePicker extends StatelessWidget {
  const MushafStylePicker({super.key});

  static Future<void> showSheet(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                Text('شكل الصفحة', style: Theme.of(context).textTheme.titleMedium),
                const MushafStylePicker(),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final selected = context.select((AppSettingsCubit c) => c.state.mushafStyle);
    final bold = context.select((AppSettingsCubit c) => c.state.boldMushaf);
    final styles = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          for (final style in MushafStyle.values)
            Expanded(
              child: _StyleCard(
                style: style,
                selected: style == selected,
                onTap: () => context.read<AppSettingsCubit>().setMushafStyle(style),
              ),
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        styles,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('خط أوضح'),
          subtitle: const Text('حروف المصحف أكثر سماكة'),
          value: bold,
          onChanged: context.read<AppSettingsCubit>().setBoldMushaf,
        ),
      ],
    );
  }
}

class _StyleCard extends StatelessWidget {
  const _StyleCard({required this.style, required this.selected, required this.onTap});

  final MushafStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (title, subtitle) = switch (style) {
      MushafStyle.warif => ('وارِف', 'الأساسي'),
      MushafStyle.ornamented => ('مزخرف', 'بإطار المصحف'),
      MushafStyle.tajweed => ('التجويد', 'إطار وألوان'),
    };
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? scheme.primaryContainer.withValues(alpha: .45) : scheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: selected ? scheme.primary : Colors.transparent, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.md),
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  CustomPaint(
                    size: const Size(60, 78),
                    painter: _ThumbPainter(
                      framed: style.framed,
                      marks: style == MushafStyle.tajweed ? TajweedColors.forBrightness(Theme.of(context).brightness) : null,
                      paper: scheme.surface,
                      line: scheme.onSurfaceVariant.withValues(alpha: .55),
                      band: scheme.primary,
                      gold: scheme.tertiary,
                    ),
                  ),
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A tiny page of lines, with or without a frame and colours.
class _ThumbPainter extends CustomPainter {
  const _ThumbPainter({
    required this.framed,
    required this.paper,
    required this.line,
    required this.band,
    required this.gold,
    this.marks,
  });

  final bool framed;
  final Color paper, line, band, gold;

  /// Colours some of the lines, for the tajweed page.
  final TajweedColors? marks;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    canvas.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(4)), Paint()..color = paper);
    if (framed) {
      canvas
        ..drawRect(page.deflate(2.5), Paint()..color = band..style = PaintingStyle.stroke..strokeWidth = 5)
        ..drawRect(page.deflate(6), Paint()..color = gold..style = PaintingStyle.stroke..strokeWidth = 1);
    }
    final inset = framed ? 12.0 : 8.0;
    final pen = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    var row = 0;
    for (var y = inset + 1; y <= size.height - inset; y += 7.5, row++) {
      canvas.drawLine(Offset(inset, y), Offset(size.width - inset, y), pen);
      if (marks case final marks?) {
        final x = inset + 2 + (row * 11) % 24;
        final rule = TajweedRule.values[row % (TajweedRule.values.length - 1)];
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 9, y),
          Paint()
            ..color = marks.of(rule)
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.framed != framed || old.marks != marks || old.paper != paper || old.line != line || old.band != band || old.gold != gold;
}
