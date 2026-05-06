import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary
  static const primary = Color(0xFF7F5600);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFF4A900);
  static const onPrimaryContainer = Color(0xFF634200);
  static const primaryFixed = Color(0xFFFFDDAE);
  static const primaryFixedDim = Color(0xFFFFBA40);
  static const onPrimaryFixed = Color(0xFF281800);
  static const onPrimaryFixedVariant = Color(0xFF604000);
  static const inversePrimary = Color(0xFFFFBA40);

  // Secondary
  static const secondary = Color(0xFF2D6A39);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFADF0B1);
  static const onSecondaryContainer = Color(0xFF326F3D);
  static const secondaryFixed = Color(0xFFB0F2B4);
  static const secondaryFixedDim = Color(0xFF95D69A);

  // Tertiary
  static const tertiary = Color(0xFFAF2E32);
  static const onTertiary = Color(0xFFFFFFFF);
  static const tertiaryContainer = Color(0xFFFF9D98);
  static const onTertiaryContainer = Color(0xFF8F151F);

  // Error
  static const error = Color(0xFFBA1A1A);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onErrorContainer = Color(0xFF93000A);

  // Surface
  static const surface = Color(0xFFFFF8F6);
  static const onSurface = Color(0xFF2A170F);
  static const onSurfaceVariant = Color(0xFF514533);
  static const surfaceVariant = Color(0xFFFFDBCE);
  static const surfaceContainer = Color(0xFFFFE9E2);
  static const surfaceContainerLow = Color(0xFFFFF1EC);
  static const surfaceContainerHigh = Color(0xFFFFE2D8);
  static const surfaceContainerHighest = Color(0xFFFFDBCE);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceBright = Color(0xFFFFF8F6);
  static const surfaceDim = Color(0xFFF8D2C4);

  // Background
  static const background = Color(0xFFFFF8F6);
  static const onBackground = Color(0xFF2A170F);

  // Others
  static const outline = Color(0xFF847560);
  static const outlineVariant = Color(0xFFD6C4AC);
  static const inverseSurface = Color(0xFF422B22);
  static const inverseOnSurface = Color(0xFFFFEDE7);
  static const surfaceTint = Color(0xFF7F5600);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        inverseSurface: AppColors.inverseSurface,
        onInverseSurface: AppColors.inverseOnSurface,
        inversePrimary: AppColors.inversePrimary,
        surfaceTint: AppColors.surfaceTint,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: GoogleFonts.manropeTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        titleTextStyle: GoogleFonts.manrope(
          color: AppColors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
