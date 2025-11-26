import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Modes de thème disponibles
enum ThemeMode { system, light, dark }

/// Service pour gérer le thème de l'application
/// Utilise SharedPreferences pour persister le choix de l'utilisateur
class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  ThemeService() {
    _loadThemeMode();
  }

  /// Charge le mode de thème depuis les préférences
  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIndex = prefs.getInt(_themeKey);

      if (savedIndex != null &&
          savedIndex >= 0 &&
          savedIndex < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[savedIndex];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement du thème: $e');
    }
  }

  /// Sauvegarde le mode de thème dans les préférences
  Future<void> _saveThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, _themeMode.index);
    } catch (e) {
      debugPrint('Erreur lors de la sauvegarde du thème: $e');
    }
  }

  /// Change le mode de thème
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
      await _saveThemeMode();
    }
  }

  /// Détermine si le mode sombre doit être utilisé
  bool isDarkMode(BuildContext context) {
    switch (_themeMode) {
      case ThemeMode.system:
        return MediaQuery.of(context).platformBrightness == Brightness.dark;
      case ThemeMode.light:
        return false;
      case ThemeMode.dark:
        return true;
    }
  }
}
