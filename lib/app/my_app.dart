import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/di/app_di.dart';
import '../core/routing/app_router.dart';
import '../core/settings/app_settings_cubit.dart';
import '../core/settings/app_settings_state.dart';
import '../core/ui/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: AppDI.settingsCubit),
        BlocProvider.value(value: AppDI.recitationCubit),
      ],
      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
        buildWhen: (a, b) => a.themeMode != b.themeMode,
        builder: (context, settings) => MaterialApp.router(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          routerConfig: appRouter,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // go_router still builds its pages with package:flutter/material.dart.
          // ignore: deprecated_member_use
          builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
        ),
      ),
    );
  }
}
