import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../services/theme_service.dart';

/// Animated Sun <-> Moon toggle button for switching between Light and Midnight Espresso themes.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();

    return ListenableBuilder(
      listenable: themeService,
      builder: (context, _) {
        final isDark = themeService.isDarkMode;

        return IconButton(
          tooltip: isDark ? 'Switch to Oat Milk Light Mode' : 'Switch to Midnight Espresso Dark Mode',
          onPressed: themeService.toggleTheme,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) {
              return RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                child: FadeTransition(opacity: anim, child: child),
              );
            },
            child: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              key: ValueKey<bool>(isDark),
              color: isDark ? AppTheme.amberCaramel : AppTheme.deepEspresso,
            ),
          ),
        );
      },
    );
  }
}
