import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFEEF1F4);
  static const surface = Color(0xFFFFFFFF);
  static const skeleton = Color(0xFFE2E6EB);
  static const ink = Color(0xFF14181F);
  static const muted = Color(0xFF5B6573);
  static const like = Color(0xFFE4576B);
  static const likeSoft = Color(0xFFFCE7EA);
  static const likeDeep = Color(0xFFB8324A);
  static const pass = Color(0xFF5B6573);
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
  BoxShadow(color: Color(0x1F14181F), blurRadius: 24, offset: Offset(0, 10)),
];

ThemeData buildAppTheme() {
  const family = AppFonts.ui;
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: family,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.like,
      primary: AppColors.like,
      onPrimary: AppColors.surface,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    ),
  );

  final text = base.textTheme;
  return base.copyWith(
    textTheme: text
        .copyWith(
          displaySmall: text.displaySmall?.copyWith(
            fontFamily: AppFonts.display,
            fontSize: 34,
            fontWeight: FontWeight.w700,
            height: 1.05,
            letterSpacing: -0.6,
          ),
          headlineMedium: text.headlineMedium?.copyWith(
            fontFamily: AppFonts.display,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 1.08,
            letterSpacing: -0.4,
          ),
          titleMedium: text.titleMedium?.copyWith(
            fontFamily: AppFonts.display,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
          bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
        )
        .apply(
          fontFamily: family,
          bodyColor: AppColors.ink,
          displayColor: AppColors.ink,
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
              ? AppColors.like
              : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: family,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.ink
              : AppColors.muted,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.like,
        foregroundColor: AppColors.surface,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: const TextStyle(
          fontFamily: family,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
