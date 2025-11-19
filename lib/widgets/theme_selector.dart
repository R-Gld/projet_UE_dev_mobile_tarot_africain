import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/theme_service.dart' as theme_svc;

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<theme_svc.ThemeService>(context);
    final isDark = themeService.isDarkMode(context);

    return AlertDialog(
      title: const Text('Thème de l\'application'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildThemeOption(
            context,
            icon: Icons.brightness_auto,
            title: 'Système',
            subtitle: 'Suit les paramètres du système',
            mode: theme_svc.ThemeMode.system,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            icon: Icons.light_mode,
            title: 'Clair',
            subtitle: 'Thème lumineux',
            mode: theme_svc.ThemeMode.light,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
          _buildThemeOption(
            context,
            icon: Icons.dark_mode,
            title: 'Sombre',
            subtitle: 'Thème sombre',
            mode: theme_svc.ThemeMode.dark,
            currentMode: themeService.themeMode,
            isDark: isDark,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }

  Widget _buildThemeOption(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required theme_svc.ThemeMode mode,
        required theme_svc.ThemeMode currentMode,
        required bool isDark,
      }) {
    final isSelected = currentMode == mode;
    final themeService = Provider.of<theme_svc.ThemeService>(context, listen: false);

    return InkWell(
      onTap: () {
        themeService.setThemeMode(mode);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Colors.green.shade900 : Colors.green.shade100)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.green.withAlpha(51)
                    : Colors.grey.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.green : Colors.grey.shade600,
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
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
          ],
        ),
      ),
    );
  }
}