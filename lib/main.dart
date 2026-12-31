import '../../providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'config/config.dart';
import 'theme/app_theme.dart';
import 'config/app_providers.dart';
import 'screens/splash/splash_wrapper.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoepApp());
}

class GoepApp extends StatelessWidget {
  const GoepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.providers,
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return ToastificationWrapper(
            child: MaterialApp(
              title: AppConfig.appTitle,
              theme: AppTheme.theme,
              darkTheme: AppTheme.darkTheme,
              themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
              builder: (context, child) {
                final mediaQuery = MediaQuery.of(context);
                return MediaQuery(
                  data: mediaQuery.copyWith(
                    textScaler: const TextScaler.linear(1.15),
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              debugShowCheckedModeBanner: false,
              home: const SplashWrapper(),
            ),
          );
        },
      ),
    );
  }
}
