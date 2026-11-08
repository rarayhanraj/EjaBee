import 'dart:math' as math;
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
      expect(extLight.statsWrongBar, equals(const Color(0xFFEF4444)));
      expect(extLight.statsWrongFg, equals(const Color(0xFFDC2626)));

      const extDark = AppThemeExtension.dark;
      expect(extDark.surfaceCard, equals(const Color(0xFF1F293D)));
      expect(extDark.surfaceElevated, equals(const Color(0xFF2A364E)));
      expect(extDark.borderHairline, equals(const Color(0xFF45556F)));
      expect(extDark.statsWrongBar, equals(const Color(0xFFFF7A7A)));
      expect(extDark.statsWrongFg, equals(const Color(0xFFFF7A7A)));
    });

    test('Stats wrong tokens achieve required WCAG contrast against card surfaces', () {
      double luminance(Color color) {
        double channel(int val) {
          final v = val / 255.0;
          return v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
        }
        return 0.2126 * channel((color.r * 255).round()) +
               0.7152 * channel((color.g * 255).round()) +
               0.0722 * channel((color.b * 255).round());
      }

      double contrast(Color c1, Color c2) {
        final l1 = luminance(c1);
        final l2 = luminance(c2);
        final lighter = math.max(l1, l2);
        final darker = math.min(l1, l2);
        return (lighter + 0.05) / (darker + 0.05);
      }

      // Light mode: Card surface is #FFFFFF
      const lightCard = Color(0xFFFFFFFF);
      final lightBarContrast = contrast(AppThemeExtension.light.statsWrongBar, lightCard);
      final lightFgContrast = contrast(AppThemeExtension.light.statsWrongFg, lightCard);

      // Bar must achieve >= 3.0:1 (UI components / graphical objects)
      expect(lightBarContrast, greaterThanOrEqualTo(3.0));
      expect(lightBarContrast, closeTo(3.76, 0.05));

      // Fg text must achieve >= 4.5:1 (WCAG AA normal text)
      expect(lightFgContrast, greaterThanOrEqualTo(4.5));
      expect(lightFgContrast, closeTo(4.83, 0.05));

      // Dark mode: Card surface is #1F293D
      const darkCard = Color(0xFF1F293D);
      final darkContrast = contrast(AppThemeExtension.dark.statsWrongFg, darkCard);
      expect(darkContrast, greaterThanOrEqualTo(4.5));
      expect(darkContrast, closeTo(5.76, 0.05));
    });

    test('AppConstants matches PRD 1.1 parameters', () {
      expect(AppConstants.appName, equals('EjaBee'));
      expect(AppConstants.appIdentifier, equals('com.ejabee.app'));
      expect(AppConstants.ttsDefaultLocale, equals('en-US'));
      expect(AppConstants.ttsDefaultSpeechRate, equals(0.5));
      expect(AppConstants.defaultSessionWindowSize, equals(10));
      expect(AppConstants.defaultFeedbackTimerSeconds, equals(5));
      expect(AppConstants.screenTransitionDurationMs, equals(150));
    });
  });
}
