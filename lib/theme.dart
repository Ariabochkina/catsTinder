import 'package:flutter/material.dart';

/// Cozy mauve / warm ivory - quieter than Tinder neon rose.
abstract final class AppColors {
  static const background = Color(0xFFF3EAE2); // Antique Lace
  static const surface = Color(0xFFFFFBF7);
  static const skeleton = Color(0xFFE0CDC9); // Bare Blush
  static const divider = Color(0xFFCFADAB); // Dusty Mauve
  static const ink = Color(0xFF2C1819);
  static const muted = Color(0xFF805B5A); // Winter Plum
  static const like = Color(0xFFB78989); // Rosewood
  static const likeSoft = Color(0xFFE0CDC9);
  static const likeDeep = Color(0xFF67232C); // Velvet Merlot
  static const pass = Color(0xFF805B5A);
  static const tag = Color(0xFFCFADAB);
  static const tagPressed = Color(0xFFB78989);
}

abstract final class AppRadii {
  static const card = 24.0;
  static const tile = 16.0;
}

abstract final class AppFonts {
  static const ui = 'Onest';
  static const display = 'Fraunces';
}

const appShadow = [
  BoxShadow(color: Color(0x1F2C1819), blurRadius: 24, offset: Offset(0, 10)),
];

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: AppFonts.ui,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.like,
      primary: AppColors.like,
      onPrimary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    ),
  );

  // Colors first, then display font on specific styles - .apply(fontFamily:)
  // would overwrite Fraunces back to Onest.
  final colored = base.textTheme.apply(
    bodyColor: AppColors.ink,
    displayColor: AppColors.ink,
  );

  return base.copyWith(
    textTheme: colored.copyWith(
      displaySmall: colored.displaySmall?.copyWith(
        fontFamily: AppFonts.display,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.05,
        letterSpacing: -0.6,
      ),
      headlineMedium: colored.headlineMedium?.copyWith(
        fontFamily: AppFonts.display,
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 1.08,
        letterSpacing: -0.4,
      ),
      titleMedium: colored.titleMedium?.copyWith(
        fontFamily: AppFonts.display,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.15,
      ),
      labelLarge: colored.labelLarge?.copyWith(
        fontFamily: AppFonts.display,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      bodyLarge: colored.bodyLarge?.copyWith(
        fontFamily: AppFonts.ui,
        fontSize: 16,
        height: 1.5,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.display,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        letterSpacing: -0.4,
        height: 1.1,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.likeSoft,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.likeDeep
              : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: AppFonts.display,
          fontSize: 13,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.muted,
          height: 1.1,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.likeDeep,
        foregroundColor: AppColors.surface,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: AppFonts.ui,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
