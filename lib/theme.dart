import 'package:flutter/material.dart';

/// Visual tokens — light dating-app language (not cream/terracotta, not purple).
abstract final class AppColors {
  static const mist = Color(0xFFEEF1F4);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14181F);
  static const muted = Color(0xFF5B6573);
  static const like = Color(0xFFE4576B);
  static const pass = Color(0xFF5B6573);
  static const breeds = Color(0xFF2F7A7A);
  static const stampLike = Color(0xFFE4576B);
  static const stampPass = Color(0xFF5B6573);
}

ThemeData buildKototinderTheme() {
  const family = 'Outfit';
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: family,
    scaffoldBackgroundColor: AppColors.mist,
    colorScheme: ColorScheme.light(
      primary: AppColors.like,
      onPrimary: AppColors.surface,
      secondary: AppColors.breeds,
      onSecondary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      error: AppColors.like,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: family,
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.mist,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: family,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.breeds.withValues(alpha: 0.14),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: family,
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? AppColors.breeds : AppColors.muted,
        );
      }),
    ),
  );
}
