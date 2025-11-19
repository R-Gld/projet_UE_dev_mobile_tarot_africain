import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../theme/theme_notifier.dart';
import '../theme/app_theme.dart';

class ThemeSwitchButton extends StatelessWidget {
  const ThemeSwitchButton({super.key});

  String _iconForTheme(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'assets/images/theme/light_mode_icon.svg';
      case AppThemeMode.dark:
        return 'assets/images/theme/dark_mode_icon.svg';
      default:
        return 'assets/images/theme/system_mode_icon.svg';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return IconButton(
      icon: SvgPicture.asset(
        _iconForTheme(themeNotifier.mode),
        width: 28,
        height: 28,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (_) => _ThemeSelector(),
        );
      },
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: SvgPicture.asset('assets/images/theme/system_mode_icon.svg', width: 28),
          title: const Text('Thème système'),
          onTap: () {
            themeNotifier.setMode(AppThemeMode.system);
            Navigator.pop(context);
          },
        ),
        ListTile(
          leading: SvgPicture.asset('assets/images/theme/light_mode_icon.svg', width: 28),
          title: const Text('Clair'),
          onTap: () {
            themeNotifier.setMode(AppThemeMode.light);
            Navigator.pop(context);
          },
        ),
        ListTile(
          leading: SvgPicture.asset('assets/images/theme/dark_mode_icon.svg', width: 28),
          title: const Text('Sombre'),
          onTap: () {
            themeNotifier.setMode(AppThemeMode.dark);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
