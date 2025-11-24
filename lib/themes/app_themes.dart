import 'package:flutter/material.dart';

/// Définitions des thèmes clair et sombre de l'application
class AppThemes {
  static const MaterialColor primaryColor = Colors.purple;
  static const MaterialAccentColor primaryAccentColor = Colors.purpleAccent;

  // ========== THÈME CLAIR ==========
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: primaryColor,
    primaryColor: primaryColor,
    scaffoldBackgroundColor: Colors.white,

    appBarTheme: AppBarTheme(
      backgroundColor: primaryColor.shade700,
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
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
    ),

    colorScheme: ColorScheme.light(
      primary: primaryColor,
      secondary: primaryAccentColor.shade400,
      surface: Colors.white,
      error: Colors.red.shade400,
    ),
  );

  // ========== THÈME SOMBRE ==========
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: primaryColor,
    primaryColor: primaryColor,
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
        backgroundColor: primaryColor.shade700,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
    ),

    colorScheme: ColorScheme.dark(
      primary: primaryColor,
      secondary: primaryAccentColor.shade700,
      surface: const Color(0xFF1E1E1E),
      error: Colors.red.shade300,
    ),
  );

  // ========== COULEURS ADAPTATIVES ==========

  /// Couleur de fond pour le jeu
  static Color getGameBackground(BuildContext context, bool isDark) {
    return isDark ? const Color(0xFF1F1F1F) : primaryColor.shade200;
  }

  /// Dégradé pour l'écran d'accueil
  static LinearGradient getHomeGradient(BuildContext context, bool isDark) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [primaryColor.shade900, primaryColor.shade900]
          : [primaryColor.shade700, primaryColor.shade300],
    );
  }

  /// Couleur pour le container de la zone de jeu (joueur en cours)
  static Color getPlayerAreaActive(bool isDark) {
    return isDark ? primaryColor.shade800 : primaryColor.shade300;
  }

  /// Couleur pour le container de la zone de jeu (joueur en attente)
  static Color getPlayerAreaInactive(bool isDark) {
    return isDark ? primaryColor.shade900 : primaryColor.shade200;
  }

  /// Couleur pour les bordures de sélection
  static Color get selectionBorder => primaryColor;

  /// Couleur pour les textes importants
  static Color get importantText => primaryColor.shade700;

  /// Couleur pour les overlays semi-transparents (mode clair)
  static Color get overlayLight => Colors.white.withAlpha(230);

  /// Couleur pour les overlays semi-transparents (mode sombre)
  static Color get overlayDark => Colors.white.withAlpha(204);

  /// Couleur pour les overlays très transparents
  static Color overlayVeryLight(bool isDark) {
    return isDark
        ? Colors.white.withAlpha(26)
        : Colors.white.withAlpha(51);
  }
}