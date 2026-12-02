import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/l10n/app_strings.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';
import 'package:wallos_mobile/features/wallos/data/wallos_controller.dart';
import 'package:wallos_mobile/features/wallos/presentation/connect_screen.dart';
import 'package:wallos_mobile/features/wallos/presentation/wallos_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = WallosController();
  unawaited(controller.initialize());
  runApp(WallosApp(controller: controller));
}

class WallosApp extends StatelessWidget {
  const WallosApp({required this.controller, super.key});

  final WallosController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final s = controller.settings;
        return AppStringsScope(
          strings: controller.l10n,
          child: MaterialApp(
            title: 'Wallos',
            debugShowCheckedModeBanner: false,
            locale: Locale(controller.languageCode),
            supportedLocales: const <Locale>[Locale('en'), Locale('tr')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            themeMode: controller.themeMode,
            theme: buildWallosTheme(
              brightness: Brightness.light,
              colorTheme: s.colorTheme,
              customColors: s.customColors,
            ),
            darkTheme: buildWallosTheme(
              brightness: Brightness.dark,
              colorTheme: s.colorTheme,
              customColors: s.customColors,
            ),
            home: controller.isInitializing
                ? const _SplashScreen()
                : (controller.isConnected
                      ? WallosShell(controller: controller)
                      : ConnectScreen(controller: controller)),
          ),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
