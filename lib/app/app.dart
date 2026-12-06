import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_state_widgets.dart';
import '../screens/login/login_screen.dart';
import '../screens/shell/main_shell_screen.dart';
import 'app_config.dart';
import 'app_scope.dart';

class SafeRideBusApp extends StatelessWidget {
  const SafeRideBusApp({
    super.key,
    required this.coordinator,
  });

  final BusAppCoordinator coordinator;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      coordinator: coordinator,
      child: ListenableBuilder(
        listenable: coordinator,
        builder: (context, _) {
          final isDark = coordinator.settingsController.isDarkMode;
          final isAuthenticated = coordinator.authController.isAuthenticated;

          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            scrollBehavior: const SoothingScrollBehavior(),
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            themeAnimationDuration: const Duration(milliseconds: 260),
            themeAnimationCurve: Curves.easeOutCubic,
            home: !coordinator.isInitialized
                ? const Scaffold(
                    body: AppLoadingView(
                      message: 'Restoring local trip & attendance state...',
                    ),
                  )
                : AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: isAuthenticated
                        ? const MainShellScreen(key: ValueKey('main-shell'))
                        : const LoginScreen(key: ValueKey('login-screen')),
                  ),
          );
        },
      ),
    );
  }
}
