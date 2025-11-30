import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/theme_service.dart' as own_theme_service;
import '../../themes/app_themes.dart';
import '../../constants/app_strings.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<own_theme_service.ThemeService>(context);
    final isDark = themeService.isDarkMode(context);

    return AlertDialog(
      title: const Text(AppStrings.themeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildThemeOption(
            context,
            icon: Icons.brightness_auto,
            title: AppStrings.themeSystem,
            subtitle: AppStrings.themeSystemDesc,
            mode: own_theme_service.ThemeMode.system,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            icon: Icons.light_mode,
            title: AppStrings.themeLight,
            subtitle: AppStrings.themeLightDesc,
            mode: own_theme_service.ThemeMode.light,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            icon: Icons.dark_mode,
            title: AppStrings.themeDark,
            subtitle: AppStrings.themeDarkDesc,
            mode: own_theme_service.ThemeMode.dark,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.closeButton),
        ),
      ],
    );
  }

  /// Construire une option de thème
  /// Prends en paramètre le build [context] et les détails de l'option:
  /// - [icon] : l'icône à afficher
  /// - [title] : le titre de l'option
  /// - [subtitle] : la description de l'option
  /// - [mode] : le mode de thème associé à l'option
  /// - [currentMode] : le mode de thème actuellement sélectionné
  /// - [isDark] : si le thème actuel est sombre
  Widget _buildThemeOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required own_theme_service.ThemeMode mode,
    required own_theme_service.ThemeMode currentMode,
    required bool isDark,
  }) {
    final isSelected = currentMode == mode;
    final themeService = Provider.of<own_theme_service.ThemeService>(
      context,
      listen: false,
    );

    return InkWell(
      onTap: () {
        themeService.setThemeMode(mode);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                    ? AppThemes.primaryColor.shade900
                    : AppThemes.primaryColor.shade100)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppThemes.primaryColor : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppThemes.primaryColor.withAlpha(51)
                    : Colors.grey.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected
                    ? AppThemes.primaryColor
                    : Colors.grey.shade600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppThemes.primaryColor),
          ],
        ),
      ),
    );
  }
}
