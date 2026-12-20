import 'package:flutter/material.dart';

class AppColors {
  // Santorini Blue Palette (user requested)
  static const Color santoriniDeep = Color(0xFF325372);
  static const Color santoriniSky = Color(0xFF4C9ACC);
  static const Color santoriniCloud = Color(0xFFE4E3E6);

  // Light neutrals (crisp white background)
  static const Color surfaceBg = Color(0xFFFFFFFF);
  static const Color cardBg = Colors.white;
  static const Color subtleFill = Color(0xFFF4F6F9);
  static const Color borderSubtle = Color(0xFFE4E3E6);
  static const Color textPrimary = Color(0xFF1A2938);
  static const Color textMuted = Color(0xFF5A6B7C);

  // Dark neutrals
  static const Color darkSurface = Color(0xFF0E1721);
  static const Color darkCard = Color(0xFF162433);
  static const Color darkBorder = Color(0xFF263B52);
  static const Color darkMuted = Color(0xFF9AB0C6);

  // Semantic colors
  static const Color success = Color(0xFF0F8A65);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  // Compatibility aliases used across screens
  static const Color obsidian = santoriniDeep;
  static const Color obsidianSoft = darkCard;
  static const Color mintAccent = santoriniSky;
  static const Color mintSoft = Color(0xFFE3F0F8);
  static const Color oceanDeep = santoriniDeep;
  static const Color oceanPrimary = santoriniDeep;
  static const Color oceanCyan = santoriniSky;
}

class AppTheme {
  AppTheme._();

  static const double cardRadius = 16;
  static const double chipRadius = 10;

  static LinearGradient heroCardGradient(
    Brightness brightness, {
    bool isAdmin = false,
  }) {
    if (brightness == Brightness.dark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isAdmin
            ? const [Color(0xFF1B3046), Color(0xFF0E1721)]
            : const [Color(0xFF325372), Color(0xFF1E3750)],
      );
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isAdmin
          ? const [Color(0xFF223A51), Color(0xFF325372)]
          : const [Color(0xFF325372), Color(0xFF4C9ACC)],
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.santoriniDeep,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDFEEF7),
      onPrimaryContainer: Color(0xFF1E3750),
      secondary: AppColors.santoriniSky,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.santoriniCloud,
      onSecondaryContainer: AppColors.textPrimary,
      tertiary: AppColors.santoriniSky,
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFFEAF3FA),
      onTertiaryContainer: AppColors.santoriniDeep,
      error: AppColors.danger,
      onError: Colors.white,
      surface: AppColors.surfaceBg,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textMuted,
      outline: AppColors.borderSubtle,
      outlineVariant: AppColors.santoriniCloud,
      surfaceContainerHighest: AppColors.santoriniCloud,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surfaceBg,
        foregroundColor: AppColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.santoriniCloud),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFDFEEF7),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.santoriniDeep : AppColors.textMuted,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.subtleFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.santoriniDeep,
            width: 1.6,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.santoriniDeep,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.santoriniSky,
      onPrimary: AppColors.darkSurface,
      primaryContainer: AppColors.santoriniDeep,
      onPrimaryContainer: Colors.white,
      secondary: Color(0xFF7CB7DD),
      onSecondary: AppColors.darkSurface,
      secondaryContainer: AppColors.darkCard,
      onSecondaryContainer: Color(0xFFE4E3E6),
      tertiary: AppColors.santoriniSky,
      onTertiary: AppColors.darkSurface,
      tertiaryContainer: Color(0xFF1F3852),
      onTertiaryContainer: Colors.white,
      error: Color(0xFFF87171),
      onError: AppColors.darkSurface,
      surface: AppColors.darkSurface,
      onSurface: Color(0xFFF1F5F9),
      onSurfaceVariant: AppColors.darkMuted,
      outline: AppColors.darkBorder,
      outlineVariant: AppColors.darkBorder,
      surfaceContainerHighest: AppColors.darkCard,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: Color(0xFFF1F5F9),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Color(0xFFF1F5F9),
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.darkCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.santoriniDeep,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.santoriniSky,
            width: 1.6,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.santoriniSky,
          foregroundColor: AppColors.darkSurface,
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
