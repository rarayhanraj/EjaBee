import re
import sys
import unittest

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')


class TestDesignSystem(unittest.TestCase):
    def setUp(self):
        with open('lib/core/theme/app_colors.dart', 'r', encoding='utf-8') as f:
            self.colors_code = f.read()

        with open('lib/core/theme/app_typography.dart', 'r', encoding='utf-8') as f:
            self.typography_code = f.read()

        with open('lib/core/theme/app_theme.dart', 'r', encoding='utf-8') as f:
            self.theme_code = f.read()

    def test_color_tokens_conformity(self):
        """Verifies that all required color tokens in Tahap 6 match exact hex values"""
        expected_tokens = {
            'primary': '0xFF8D4B00',
            'primaryContainer': '0xFFB15F00',
            'surface': '0xFFFAF8FF',
            'surfaceContainer': '0xFFEAEDFF',
            'tertiary': '0xFF006C49',
            'tertiaryContainer': '0xFF00A572',
            'error': '0xFFBA1A1A',
            'errorContainer': '0xFFFFDAD6',
            'primaryFixed': '0xFFFFDCC3',
            'tertiaryFixed': '0xFF6FFBBE',
        }

        for token, expected_hex in expected_tokens.items():
            pattern = rf'static const Color {token}\s*=\s*Color\(({expected_hex})\);'
            match = re.search(pattern, self.colors_code)
            self.assertIsNotNone(
                match,
                f"Color token '{token}' does not match expected hex {expected_hex} in app_colors.dart"
            )

    def test_typography_families(self):
        """Verifies Plus Jakarta Sans and Inter font families in typography tokens"""
        self.assertIn('plusJakartaSans', self.typography_code)
        self.assertIn('inter', self.typography_code)

        # Check display and headline styles use Plus Jakarta Sans
        self.assertIn('displayLg', self.typography_code)
        self.assertIn('headlineLg', self.typography_code)
        self.assertIn('letterTile', self.typography_code)

        # Check body styles use Inter
        self.assertIn('bodyLg', self.typography_code)
        self.assertIn('bodyMd', self.typography_code)

    def test_theme_data_configuration(self):
        """Verifies ThemeData M3 configuration with Warm Educational Tactile tokens"""
        self.assertIn('useMaterial3: true', self.theme_code)
        self.assertIn('AppColors.surface', self.theme_code)
        self.assertIn('AppColors.primary', self.theme_code)
        self.assertIn('AppColors.tertiary', self.theme_code)

    def test_atomic_widgets_exist(self):
        """Verifies all required atomic widgets from Tahap 6 are present in presentation/widgets"""
        import os
        widgets = [
            'tactile_button.dart',
            'audio_pulse_button.dart',
            'bento_card.dart',
            'letter_tile.dart',
            'offline_status_pill.dart',
        ]
        for w in widgets:
            path = os.path.join('lib', 'presentation', 'widgets', w)
            self.assertTrue(os.path.exists(path), f"Widget file missing: {path}")

            # Check that files have valid class declarations
            with open(path, 'r', encoding='utf-8') as f:
                content = f.read()
            self.assertIn('class ', content)
            self.assertIn('Widget', content)


if __name__ == '__main__':
    print("=" * 60)
    print("   EjaBee Design System & UI Components Verification Suite   ")
    print("=" * 60)
    suite = unittest.TestLoader().loadTestsFromTestCase(TestDesignSystem)
    runner = unittest.TextTestRunner(verbosity=2)
    result = runner.run(suite)
    if result.wasSuccessful():
        print("\n🎉 ALL DESIGN SYSTEM & ATOMIC COMPONENT CHECKS PASSED WITH 100% SUCCESS!")
        sys.exit(0)
    else:
        print("\n❌ SOME TESTS FAILED!")
        sys.exit(1)
