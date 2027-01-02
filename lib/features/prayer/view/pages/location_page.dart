import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/app_di.dart';
import '../../../../core/ui/app_spacing.dart';
import '../../domain/repos/prayer_repo.dart';
import '../cubit/location_cubit.dart';

class LocationPage extends StatelessWidget {
  const LocationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocationCubit(
        AppDI.prayerRepo,
        AppDI.locationService,
        AppDI.prayerAlerts,
      ),
      child: const _LocationView(),
    );
  }
}

class _LocationView extends StatelessWidget {
  const _LocationView();

  static String problemText(LocationProblem p) => switch (p) {
    LocationProblem.serviceOff =>
      'خدمة الموقع متوقفة. فعّلها من إعدادات الهاتف، أو اختر مدينتك من القائمة.',
    LocationProblem.denied =>
      'نحتاج إلى إذن الموقع لحساب المواقيت. أو اختر مدينتك من القائمة.',
    LocationProblem.deniedForever =>
      'إذن الموقع غير مفعّل للتطبيق. فعّله من الإعدادات أو اختر مدينتك.',
    LocationProblem.failed =>
      'تعذّر تحديد موقعك الآن. حاول مرة أخرى أو اختر مدينتك.',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<LocationCubit>();
    final current = AppDI.prayerRepo.location;
    final scheme = Theme.of(context).colorScheme;
    return BlocConsumer<LocationCubit, LocationState>(
      listenWhen: (a, b) => b.saved != null && a.saved == null,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, s) => Scaffold(
        appBar: AppBar(title: const Text('موقعك')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            if (current != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Text(
                  'الموقع الحالي: ${current.name}',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: s.locating ? null : cubit.useGps,
              icon: s.locating
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: Text(s.locating ? 'جارٍ تحديد موقعك…' : 'استخدم موقعي (GPS)'),
            ),
            if (s.problem != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Text(
                      problemText(s.problem!),
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    if (s.problem == LocationProblem.deniedForever ||
                        s.problem == LocationProblem.serviceOff)
                      TextButton(
                        onPressed: cubit.openSettings,
                        child: const Text('فتح الإعدادات'),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            Text(
              'أو اختر مدينتك',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              onChanged: cubit.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن مدينة أو دولة',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final c in s.cities)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_city_outlined),
                title: Text(
                  c.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(c.country),
                trailing: current?.name == c.name
                    ? Icon(Icons.check_circle, color: scheme.primary)
                    : null,
                onTap: () => cubit.pick(c),
              ),
            if (s.cities.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'مدينتك ليست في القائمة؟ استخدم GPS.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
