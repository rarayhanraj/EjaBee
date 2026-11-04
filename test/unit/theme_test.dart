import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/core/theme/app_colors.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/core/theme/app_theme_extension.dart';
import 'package:ejabee/core/theme/app_typography.dart';

void main() {
  group('Theme & Design Tokens Validation', () {
    test('AppColors matches Modern Clean Educational Bento DESIGN.md', () {
      expect(AppColors.primary, equals(const Color(0xFFF59E0B)));
      expect(AppColors.primaryContainer, equals(const Color(0xFFFFDDB8)));
      expect(AppColors.secondary, equals(const Color(0xFF6D3BD7)));
      expect(AppColors.secondaryContainer, equals(const Color(0xFFE9DDFF)));
      expect(AppColors.tertiary, equals(const Color(0xFF00714D)));
      expect(AppColors.tertiaryContainer, equals(const Color(0xFF6CF8BB)));
      expect(AppColors.surface, equals(const Color(0xFFF9F9FF)));
      expect(AppColors.error, equals(const Color(0xFFBA1A1A)));
      expect(AppColors.errorContainer, equals(const Color(0xFFFFD8D8)));
    });

    test('ColorScheme M3 mappings match DESIGN.md section 2.3', () {
      const light = AppTheme.colorSchemeLight;
      expect(light.brightness, equals(Brightness.light));
      expect(light.primary, equals(const Color(0xFFF59E0B)));
      expect(light.onPrimary, equals(const Color(0xFFFFFFFF)));
      expect(light.primaryContainer, equals(const Color(0xFFFFDDB8)));
      expect(light.onPrimaryContainer, equals(const Color(0xFF613B00)));
      expect(light.secondary, equals(const Color(0xFF6D3BD7)));
      expect(light.secondaryContainer, equals(const Color(0xFFE9DDFF)));
      expect(light.tertiary, equals(const Color(0xFF00714D)));
      expect(light.tertiaryContainer, equals(const Color(0xFF6CF8BB)));
      expect(light.surface, equals(const Color(0xFFF9F9FF)));
      expect(light.onSurface, equals(const Color(0xFF111C2D)));

      const dark = AppTheme.colorSchemeDark;
      expect(dark.brightness, equals(Brightness.dark));
      expect(dark.primary, equals(const Color(0xFFFFB95F)));
      expect(dark.onPrimary, equals(const Color(0xFF452B00)));
      expect(dark.secondary, equals(const Color(0xFFCFBCFF)));
      expect(dark.surface, equals(const Color(0xFF0F141C)));
      expect(dark.onSurface, equals(const Color(0xFFE6EDF8)));
    });

    test('AppTypography scales match DESIGN.md section 3.2', () {
      expect(AppTypography.displayLg.fontSize, equals(32));
      expect(AppTypography.displayLg.fontWeight, equals(FontWeight.w800));
      expect(AppTypography.headlineLg.fontSize, equals(24));
      expect(AppTypography.headlineLg.fontWeight, equals(FontWeight.w700));
      expect(AppTypography.headlineMd.fontSize, equals(20));
      expect(AppTypography.headlineMd.fontWeight, equals(FontWeight.w700));
      expect(AppTypography.titleLg.fontSize, equals(18));
      expect(AppTypography.titleLg.fontWeight, equals(FontWeight.w700));
      expect(AppTypography.titleMd.fontSize, equals(16));
      expect(AppTypography.titleMd.fontWeight, equals(FontWeight.w600));
      expect(AppTypography.bodyLg.fontSize, equals(16));
      expect(AppTypography.bodyMd.fontSize, equals(14));
      expect(AppTypography.bodySm.fontSize, equals(12));
      expect(AppTypography.labelLg.fontSize, equals(14));
      expect(AppTypography.labelMd.fontSize, equals(12));
      expect(AppTypography.labelSm.fontSize, equals(11));
      expect(AppTypography.letterTile.fontSize, equals(22));
    });

    test('AppThemeExtension defines required component tokens and contrasts', () {
      const extLight = AppThemeExtension.light;
      expect(extLight.cardAmbientShadow.isNotEmpty, isTrue);
      expect(extLight.primaryCtaShadow.isNotEmpty, isTrue);
      expect(extLight.modalBarrierColor, equals(const Color(0x99263143)));
      expect(extLight.letterTileMatchBg, equals(const Color(0xFF6CF8BB)));
      expect(extLight.letterTileSubstitutionBg, equals(const Color(0xFFFFD8D8)));

      const extDark = AppThemeExtension.dark;
      expect(extDark.surfaceCard, equals(const Color(0xFF19202E)));
      expect(extDark.surfaceElevated, equals(const Color(0xFF242D3D)));
      expect(extDark.borderHairline, equals(const Color(0xFF334155)));
    });

    test('AppConstants matches PRD 1.1 parameters', () {
      expect(AppConstants.appName, equals('EjaBee'));
      expect(AppConstants.appIdentifier, equals('com.ejabee.app'));
      expect(AppConstants.ttsDefaultLocale, equals('en-US'));
      expect(AppConstants.ttsDefaultSpeechRate, equals(0.5));
      expect(AppConstants.defaultSessionWindowSize, equals(10));
      expect(AppConstants.defaultFeedbackTimerSeconds, equals(3));
      expect(AppConstants.screenTransitionDurationMs, equals(200));
    });
  });
}
