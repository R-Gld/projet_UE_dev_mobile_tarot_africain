import 'package:flutter/material.dart';

/// Définitions des thèmes clair et sombre de l'application
class AppThemes {
  // Couleurs communes
  static const Color primaryGreen = Color(0xFF388E3C);
  static const Color primaryGreenDark = Color(0xFF2E7D32);

  // Thème clair
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: Colors.purple,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: Colors.white,

    appBarTheme: AppBarTheme(
      backgroundColor: Colors.purple.shade700,
      foregroundColor: Colors.white,
      elevation: 2,
    ),

    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
    ),

    colorScheme: ColorScheme.light(
      primary: primaryGreen,
      secondary: Colors.purpleAccent.shade400,
      surface: Colors.white,
      error: Colors.red.shade400,
    ),
  );

  // Thème sombre
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: Colors.purple,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: const Color(0xFF121212),

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1F1F1F),
      foregroundColor: Colors.white,
      elevation: 2,
    ),

    cardTheme: const CardThemeData(
      color: Color(0xFF1E1E1E),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple.shade700,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
    ),

    colorScheme: ColorScheme.dark(
      primary: primaryGreen,
      secondary: Colors.purpleAccent.shade700,
      surface: const Color(0xFF1E1E1E),
      error: Colors.red.shade300,
    ),
  );

  /// Couleurs adaptatives pour le fond du jeu
  /// Prends en paramètre le build [context] et un booléen [isDark]
  /// qui indique si le thème actuel est sombre
  static Color getGameBackground(BuildContext context, bool isDark) {
    return isDark ? const Color(0xFF1F1F1F) : Colors.purple.shade200;
  }

  /// Dégradé adaptatif pour l'écran d'accueil
  /// Prends en paramètre le build [context] et un booléen [isDark]
  /// qui indique si le thème actuel est sombre
  static LinearGradient getHomeGradient(BuildContext context, bool isDark) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [
            Colors.purple.shade900,
            Colors.purple.shade800,
          ]
          : [
            Colors.purple.shade700,
            Colors.purple.shade300,
      ],
    );
  }
}