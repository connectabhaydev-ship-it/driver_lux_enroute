import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:toastification/toastification.dart';

import '../config/env/environment_config.dart';
import '../core/design_system/design_system.dart';
import '../core/global/global.dart';
import '../core/localization/localization.dart';
import '../core/services/navigation_service/router.dart';
import '../features/app_update/presentation/widgets/app_update_gate.dart';
import '../injection_container.dart';
import 'flavor_banner.dart';
import 'text_settings_lock.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return TextSettingsLock(
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(storage: preferencesStorage)),
          BlocProvider(create: (_) => LocaleCubit(storage: preferencesStorage)),
        ],
        child: ToastificationWrapper(
          // Full width: the toast sets its own side margin.
          config: const ToastificationConfig(itemWidth: double.infinity),
          child: Builder(
            builder: (context) {
              final themeMode = context.watch<ThemeCubit>().state;
              final locale = context.select(
                (LocaleCubit c) => c.state.currentLocale,
              );
              return MaterialApp.router(
                title: EnvironmentConfig.instance.appName,
                // The flavor banner (DEV / STAGING) replaces Flutter's DEBUG ribbon.
                debugShowCheckedModeBanner: false,
                theme: AppLightTheme.theme,
                darkTheme:
                    AppDarkTheme.theme, // null until a dark palette is designed
                themeMode: themeMode,
                locale: locale,
                supportedLocales: AppLocale.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                routerConfig: router,
                builder: (context, child) => FlavorBanner(
                  environment: EnvironmentConfig.instance.environment,
                  // Skeletons follow the app theme, not the phone's dark mode.
                  child: SkeletonizerConfig(
                    data: SkeletonizerConfigData(
                      brightness: Theme.of(context).brightness,
                    ),
                    child: AppUpdateGate(
                      router: router,
                      child: child ?? const SizedBox.shrink(),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
