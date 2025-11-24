import 'package:flutter/material.dart';

/// Définitions des thèmes clair et sombre de l'application
class AppThemes {
  // ========== COULEURS PRIMAIRES ==========
  // Changez cette couleur pour modifier la couleur primaire de toute l'app
  static const MaterialColor primaryColor = Colors.purple;

  // Variations de la couleur primaire
  static Color get primary50 => primaryColor.shade50;
  static Color get primary100 => primaryColor.shade100;
  static Color get primary200 => primaryColor.shade200;
  static Color get primary300 => primaryColor.shade300;
  static Color get primary400 => primaryColor.shade400;
  static Color get primary500 => primaryColor.shade500;
  static Color get primary600 => primaryColor.shade600;
  static Color get primary700 => primaryColor.shade700;
  static Color get primary800 => primaryColor.shade800;
  static Color get primary900 => primaryColor.shade900;

  // Couleurs secondaires (actuellement inutilisées mais prêtes pour extension)
  static const Color primaryGreen = Color(0xFF388E3C);
  static const Color primaryGreenDark = Color(0xFF2E7D32);

  // ========== THÈME CLAIR ==========
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primarySwatch: primaryColor,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: Colors.white,

    appBarTheme: AppBarTheme(
      backgroundColor: primary700,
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
      primary: primaryGreen,
      secondary: Colors.purpleAccent.shade400,
      surface: Colors.white,
      error: Colors.red.shade400,
    ),
  );

  // ========== THÈME SOMBRE ==========
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primarySwatch: primaryColor,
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
        backgroundColor: primary700,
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

  // ========== COULEURS ADAPTATIVES ==========

  /// Couleur de fond pour le jeu
  static Color getGameBackground(BuildContext context, bool isDark) {
    return isDark ? const Color(0xFF1F1F1F) : primary200;
  }

  /// Dégradé pour l'écran d'accueil
  static LinearGradient getHomeGradient(BuildContext context, bool isDark) {
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: isDark
          ? [primary900, primary800]
          : [primary700, primary300],
    );
  }

  /// Couleur pour le container de la zone de jeu (joueur en cours)
  static Color getPlayerAreaActive(bool isDark) {
    return isDark ? primary800 : primary300;
  }

  /// Couleur pour le container de la zone de jeu (joueur en attente)
  static Color getPlayerAreaInactive(bool isDark) {
    return isDark ? primary900 : primary200;
  }

  /// Couleur pour les bordures de sélection
  static Color get selectionBorder => primaryColor;

  /// Couleur pour les textes importants
  static Color get importantText => primary700;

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