import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/theme_service.dart' as theme_svc;
import 'themes/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const TarotAfricainApp());
}

class TarotAfricainApp extends StatelessWidget {
  const TarotAfricainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => theme_svc.ThemeService(),
      child: Consumer<theme_svc.ThemeService>(
        builder: (context, themeService, _) {
          return MaterialApp(
            title: 'Tarot Africain',
            theme: AppThemes.lightTheme,
            darkTheme: AppThemes.darkTheme,
            themeMode: _getFlutterThemeMode(themeService.themeMode),
            home: const HomeScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  /// Convertit notre ThemeMode personnalisé vers le ThemeMode de Flutter
  /// (ils ont le même nom d'où le `import '' as theme_svc`)
  ThemeMode _getFlutterThemeMode(theme_svc.ThemeMode mode) {
    switch (mode) {
      case theme_svc.ThemeMode.system:
        return ThemeMode.system;
      case theme_svc.ThemeMode.light:
        return ThemeMode.light;
      case theme_svc.ThemeMode.dark:
        return ThemeMode.dark;
    }
  }
}
