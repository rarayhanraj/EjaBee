import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/core/theme/app_colors.dart';

void main() {
  group('Theme & Design Tokens Validation', () {
    test('AppColors matches Warm Educational Tactile design system', () {
      expect(AppColors.primary.value, equals(0xFF8D4B00));
      expect(AppColors.primaryContainer.value, equals(0xFFB15F00));
      expect(AppColors.secondary.value, equals(0xFF855300));
      expect(AppColors.secondaryContainer.value, equals(0xFFFEA619));
      expect(AppColors.tertiary.value, equals(0xFF006C49));
      expect(AppColors.surface.value, equals(0xFFFAF8FF));
      expect(AppColors.error.value, equals(0xFFBA1A1A));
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
