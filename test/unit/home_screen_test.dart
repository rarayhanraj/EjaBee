import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/home_screen.dart';
import 'package:ejabee/presentation/widgets/bee_mascot.dart';

void main() {
  Widget buildTestApp({ThemeMode themeMode = ThemeMode.light}) {
    return ProviderScope(
      overrides: [
        overallStatsProvider.overrideWith((ref) async => {
              'streak_days': 5,
              'total_answered': 42,
              'accuracy': 85.0,
            }),
        learningDatasetProvider.overrideWith((ref) async => {'apple', 'banana', 'cat'}),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const HomeScreen(),
      ),
    );
  }

  group('HomeScreen Unit & Rendering Tests', () {
    testWidgets('renders all Bento components in Light Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // Hero Mascot & Identity
      expect(find.byType(BeeMascot), findsOneWidget);
      expect(find.text('EjaBee'), findsOneWidget);

      // Main CTA
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      // 2-Column Bento Grid: Pengaturan & Statistik
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);
      expect(find.text('Statistik'), findsOneWidget);
      expect(find.byIcon(Icons.bar_chart_rounded), findsOneWidget);

      // Verify horizontal alignment between icon and text (centered)
      final settingsIconCenter = tester.getCenter(find.byIcon(Icons.tune_rounded));
      final settingsTextCenter = tester.getCenter(find.text('Pengaturan'));
      expect((settingsIconCenter.dx - settingsTextCenter.dx).abs(), lessThan(1.0));

      final statsIconCenter = tester.getCenter(find.byIcon(Icons.bar_chart_rounded));
      final statsTextCenter = tester.getCenter(find.text('Statistik'));
      expect((statsIconCenter.dx - statsTextCenter.dx).abs(), lessThan(1.0));

      // Removed elements are absent
      expect(find.text('5 Hari'), findsNothing);
      expect(find.text('Siap Bermain'), findsNothing);
      expect(find.text('Uji Suara Pelafalan'), findsNothing);
    });

    testWidgets('renders all Bento components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.byType(BeeMascot), findsOneWidget);
      expect(find.text('EjaBee'), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Statistik'), findsOneWidget);
    });
  });
}
