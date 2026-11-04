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

      // Top Header Bar
      expect(find.text('5 Hari'), findsOneWidget);
      expect(find.text('Siap Bermain'), findsOneWidget);

      // Hero Mascot & Identity
      expect(find.byType(BeeMascot), findsOneWidget);
      expect(find.text('EjaBee'), findsOneWidget);
      expect(find.textContaining('Kata'), findsOneWidget);

      // Main CTA
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      // 2-Column Bento Grid
      expect(find.text('Statistik'), findsOneWidget);
      expect(find.byIcon(Icons.bar_chart_rounded), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.byIcon(Icons.tune_rounded), findsOneWidget);

      // Audio test row
      expect(find.text('Uji Suara Pelafalan'), findsOneWidget);
      expect(find.text('Dengarkan'), findsOneWidget);
    });

    testWidgets('renders all Bento components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.byType(BeeMascot), findsOneWidget);
      expect(find.text('EjaBee'), findsOneWidget);
      expect(find.text('Mulai'), findsOneWidget);
      expect(find.text('Statistik'), findsOneWidget);
      expect(find.text('Pengaturan'), findsOneWidget);
      expect(find.text('Dengarkan'), findsOneWidget);
    });
  });
}
