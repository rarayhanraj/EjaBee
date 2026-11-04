import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography definitions matching Modern Clean Educational Bento from docs/DESIGN.md
/// Pre-bundled 100% offline with zero network dependency.
class AppTypography {
  AppTypography._();

  static const String _headingFamily = 'Plus Jakarta Sans';
  static const String _bodyFamily = 'Inter';
  static const List<String> _fontFallback = ['Plus Jakarta Sans', 'Inter', 'Roboto', 'sans-serif'];

  // ---------------------------------------------------------------------------
  // Display & Headlines (Plus Jakarta Sans)
  // ---------------------------------------------------------------------------

  /// 32sp, 800 (ExtraBold), Line-Height 40sp (1.25), Letter-Spacing -0.5sp
  static TextStyle get displayLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 40 / 32,
        letterSpacing: -0.5,
        color: AppColors.onSurface,
      );

  static TextStyle get displayLgMobile => displayLg;

  /// 24sp, 700 (Bold), Line-Height 30sp (1.25), Letter-Spacing -0.25sp
  static TextStyle get headlineLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.25,
        color: AppColors.onSurface,
      );

  /// 20sp, 700 (Bold), Line-Height 26sp (1.30), Letter-Spacing 0sp
  static TextStyle get headlineMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: 0,
        color: AppColors.onSurface,
      );

  /// Alias for backward compatibility
  static TextStyle get headlineSm => headlineMd;

  // ---------------------------------------------------------------------------
  // Titles (Plus Jakarta Sans)
  // ---------------------------------------------------------------------------

  /// 18sp, 700 (Bold), Line-Height 24sp (1.33), Letter-Spacing 0sp
  static TextStyle get titleLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 24 / 18,
        letterSpacing: 0,
        color: AppColors.onSurface,
      );

  /// 16sp, 600 (SemiBold), Line-Height 22sp (1.375), Letter-Spacing 0sp
  static TextStyle get titleMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: 0,
        color: AppColors.onSurface,
      );

  /// 14sp, 600 (SemiBold), Line-Height 20sp (1.43), Letter-Spacing 0.1sp
  static TextStyle get titleSm => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: AppColors.onSurface,
      );

  // ---------------------------------------------------------------------------
  // Body (Inter)
  // ---------------------------------------------------------------------------

  /// 16sp, 400 (Regular), Line-Height 24sp (1.50), Letter-Spacing 0sp
  static TextStyle get bodyLg => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        letterSpacing: 0,
        color: AppColors.onSurface,
      );

  /// 14sp, 400 (Regular), Line-Height 20sp (1.43), Letter-Spacing 0sp
  static TextStyle get bodyMd => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        letterSpacing: 0,
        color: AppColors.onSurfaceVariant,
      );

  /// 12sp, 400 (Regular), Line-Height 16sp (1.33), Letter-Spacing 0sp
  static TextStyle get bodySm => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        letterSpacing: 0,
        color: AppColors.onSurfaceVariant,
      );

  // ---------------------------------------------------------------------------
  // Labels (Plus Jakarta Sans)
  // ---------------------------------------------------------------------------

  /// 14sp, 700 (Bold), Line-Height 20sp (1.43), Letter-Spacing 0.2sp
  static TextStyle get labelLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 20 / 14,
        letterSpacing: 0.2,
        color: AppColors.onSurface,
      );

  /// 12sp, 600 (SemiBold), Line-Height 16sp (1.33), Letter-Spacing 0.3sp
  static TextStyle get labelMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.3,
        color: AppColors.onSurfaceVariant,
      );

  /// 11sp, 600 (SemiBold), Line-Height 14sp (1.27), Letter-Spacing 0.4sp
  static TextStyle get labelSm => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.4,
        color: AppColors.onSurfaceVariant,
      );

  // ---------------------------------------------------------------------------
  // Custom Letter Tile Style
  // ---------------------------------------------------------------------------

  /// 22sp, 800 (ExtraBold), Line-Height 22sp (1.00), Letter-Spacing 1.0sp
  static TextStyle get letterTile => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.0,
        letterSpacing: 1.0,
        color: AppColors.onSurface,
      );

  // ---------------------------------------------------------------------------
  // Material 3 TextTheme Builder
  // ---------------------------------------------------------------------------
  static TextTheme createTextTheme(ColorScheme colorScheme) {
    return TextTheme(
      displayLarge: displayLg.copyWith(color: colorScheme.onSurface),
      headlineLarge: headlineLg.copyWith(color: colorScheme.onSurface),
      headlineMedium: headlineMd.copyWith(color: colorScheme.onSurface),
      headlineSmall: headlineMd.copyWith(color: colorScheme.onSurface),
      titleLarge: titleLg.copyWith(color: colorScheme.onSurface),
      titleMedium: titleMd.copyWith(color: colorScheme.onSurface),
      titleSmall: titleSm.copyWith(color: colorScheme.onSurface),
      bodyLarge: bodyLg.copyWith(color: colorScheme.onSurface),
      bodyMedium: bodyMd.copyWith(color: colorScheme.onSurfaceVariant),
      bodySmall: bodySm.copyWith(color: colorScheme.onSurfaceVariant),
      labelLarge: labelLg.copyWith(color: colorScheme.onSurface),
      labelMedium: labelMd.copyWith(color: colorScheme.onSurfaceVariant),
      labelSmall: labelSm.copyWith(color: colorScheme.onSurfaceVariant),
    );
  }
}
