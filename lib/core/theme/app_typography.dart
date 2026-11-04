import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Typography definitions matching Warm Educational Tactile DESIGN.md
/// Pre-bundled 100% offline with zero network dependency.
class AppTypography {
  AppTypography._();

  static const String _headingFamily = 'Plus Jakarta Sans';
  static const String _bodyFamily = 'Inter';
  static const List<String> _fontFallback = ['Roboto', 'sans-serif'];

  // Display
  static TextStyle get displayLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 40,
        fontWeight: FontWeight.w800,
        height: 48 / 40,
        letterSpacing: -0.8,
        color: AppColors.onSurface,
      );

  static TextStyle get displayLgMobile => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        height: 40 / 32,
        letterSpacing: -0.48,
        color: AppColors.onSurface,
      );

  // Headlines
  static TextStyle get headlineLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 36 / 28,
        letterSpacing: -0.28,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        letterSpacing: -0.24,
        color: AppColors.onSurface,
      );

  static TextStyle get headlineSm => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20,
        color: AppColors.onSurface,
      );

  // Titles
  static TextStyle get titleMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 24 / 18,
        color: AppColors.onSurface,
      );

  // Labels
  static TextStyle get labelLg => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 20 / 14,
        letterSpacing: 0.28,
        color: AppColors.onSurface,
      );

  static TextStyle get labelMd => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.48,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get labelSm => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 14 / 11,
        letterSpacing: 0.44,
        color: AppColors.onSurfaceVariant,
      );

  // Letter Tiles in Spelling Game
  static TextStyle get letterTile => const TextStyle(
        fontFamily: _headingFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 32 / 24,
        letterSpacing: 1.2,
        color: AppColors.onSurface,
      );

  // Body (Inter)
  static TextStyle get bodyLg => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: AppColors.onSurface,
      );

  static TextStyle get bodyMd => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: AppColors.onSurfaceVariant,
      );

  static TextStyle get bodySm => const TextStyle(
        fontFamily: _bodyFamily,
        fontFamilyFallback: _fontFallback,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        color: AppColors.onSurfaceVariant,
      );
}
