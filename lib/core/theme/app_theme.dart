import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_theme_extension.dart';
import 'app_typography.dart';

/// Complete AppTheme configuring Flutter Material 3 with Modern Clean Educational Bento
/// from docs/DESIGN.md (100% offline).
class AppTheme {
  AppTheme._();

  static const ColorScheme colorSchemeLight = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.amber500, // #F59E0B
    onPrimary: AppColors.pureWhite, // #FFFFFF
    primaryContainer: AppColors.amber100, // #FFDDB8
    onPrimaryContainer: AppColors.amber900, // #613B00
    secondary: AppColors.purple600, // #6D3BD7
    onSecondary: AppColors.pureWhite, // #FFFFFF
    secondaryContainer: AppColors.purple100, // #E9DDFF
    onSecondaryContainer: AppColors.purple950, // #23005C
    tertiary: AppColors.emerald700, // #00714D
    onTertiary: AppColors.pureWhite, // #FFFFFF
    tertiaryContainer: AppColors.mint400, // #6CF8BB
    onTertiaryContainer: AppColors.emerald950, // #002113
    error: AppColors.red600, // #BA1A1A
    onError: AppColors.pureWhite, // #FFFFFF
    errorContainer: AppColors.coral100, // #FFD8D8
    onErrorContainer: AppColors.red950, // #410002
    surface: AppColors.lightCanvas, // #F9F9FF
    onSurface: AppColors.lightTextPrimary, // #111C2D
    surfaceContainerLowest: AppColors.pureWhite, // #FFFFFF
    surfaceContainerLow: AppColors.lightSurfaceContainerLow, // #F0F3FF
    surfaceContainer: AppColors.lightSurfaceContainer, // #E7EEFF
    surfaceContainerHigh: AppColors.lightSurfaceContainerHigh, // #D8E3FB
    outline: AppColors.lightOutline, // #79747E
    outlineVariant: AppColors.lightOutlineVariant, // #E2E8F0
  );

  static const ColorScheme colorSchemeDark = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.amber300, // #FFB95F
    onPrimary: Color(0xFF452B00), // #452B00
    primaryContainer: AppColors.amber900, // #613B00
    onPrimaryContainer: AppColors.amber100, // #FFDDB8
    secondary: AppColors.purple200, // #CFBCFF
    onSecondary: AppColors.purple950, // #23005C
    secondaryContainer: Color(0xFF4F378B), // #4F378B
    onSecondaryContainer: AppColors.purple100, // #E9DDFF
    tertiary: AppColors.mint400Alt, // #6FFBBE
    onTertiary: AppColors.emeraldDarkOnTertiary, // #003824
    tertiaryContainer: AppColors.emeraldDarkContainer, // #005236
    onTertiaryContainer: AppColors.mint400Alt, // #6FFBBE
    error: AppColors.darkRedPrimary, // #FFB4AB
    onError: AppColors.red950Alt, // #690005
    errorContainer: AppColors.darkRedContainer, // #93000A
    onErrorContainer: AppColors.coral100Alt, // #FFDAD6
    surface: AppColors.darkCanvas, // #0F141C
    onSurface: AppColors.darkTextPrimary, // #E6EDF8
    surfaceContainerLowest: AppColors.darkSurfaceLowest, // #141A24
    surfaceContainerLow: AppColors.darkSurfaceContainerLow, // #19202E
    surfaceContainer: AppColors.darkSurfaceElevated, // #242D3D
    surfaceContainerHigh: AppColors.darkSurfaceHighest, // #2E384C
    outline: AppColors.darkOutline, // #64748B
    outlineVariant: AppColors.darkBorderHairline, // #334155
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorSchemeLight,
      scaffoldBackgroundColor: AppColors.lightCanvas,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: AppTypography.createTextTheme(colorSchemeLight),
      extensions: const [
        AppThemeExtension.light,
      ],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightCanvas,
        foregroundColor: AppColors.lightTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.lightTextPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.pureWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber500,
          foregroundColor: AppColors.pureWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: AppTypography.labelLg,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.amber500,
          side: const BorderSide(color: AppColors.lightOutlineVariant, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: AppTypography.labelLg,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.lightOutline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.lightOutlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.amber500, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.red600),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.pureWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
        elevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.pureWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorSchemeDark,
      scaffoldBackgroundColor: AppColors.darkCanvas,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: AppTypography.createTextTheme(colorSchemeDark),
      extensions: const [
        AppThemeExtension.dark,
      ],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkCanvas,
        foregroundColor: AppColors.darkTextPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.darkTextPrimary,
        ),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.darkBorderHairline, width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.amber300,
          foregroundColor: const Color(0xFF452B00),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          textStyle: AppTypography.labelLg,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.amber300,
          side: const BorderSide(color: AppColors.darkBorderHairline, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: AppTypography.labelLg,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.darkOutline),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.darkBorderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.darkBorderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.amber300, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: const BorderSide(color: AppColors.darkRedPrimary),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.darkSurfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(32),
        ),
        elevation: 0,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
    );
  }
}
