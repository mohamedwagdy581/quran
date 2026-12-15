import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_spacing.dart';
import '../../../../core/utils/arabic_text.dart';

/// Morning/evening card of "تقدّمك النهارده".
class TodayCard extends StatelessWidget {
  const TodayCard({
    super.key,
    required this.title,
    required this.done,
    required this.total,
    required this.doneToday,
    required this.onTap,
  });

  final String title;
  final int done;
  final int total;
  final bool doneToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final meta = TextStyle(fontSize: 12, color: scheme.onSurfaceVariant);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    doneToday ? 'تم ✓' : 'لسه',
                    style: doneToday
                        ? meta.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          )
                        : meta,
                  ),
                ],
              ),
              LinearProgressIndicator(
                value: doneToday ? 1 : (total == 0 ? 0 : done / total),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                backgroundColor: scheme.surfaceContainerHighest,
              ),
              Text(
                doneToday
                    ? 'خلصتها النهارده'
                    : '${ArabicText.digits(done)} من ${ArabicText.digits(total)}',
                style: meta,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
