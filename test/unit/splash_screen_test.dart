import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/splash_screen.dart';
import 'package:ejabee/presentation/widgets/bee_mascot.dart';

void main() {
  testWidgets('SplashScreen renders mascot, title, and version tag', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          overallStatsProvider.overrideWith((ref) async => {
                'streak_days': 5,
                'total_answered': 42,
                'accuracy': 85.0,
              }),
          learningDatasetProvider.overrideWith((ref) async => {'apple', 'banana'}),
        ],
        child: const MaterialApp(
          home: SplashScreen(),
        ),
      ),
    );

    // Initial frame
    expect(find.byType(BeeMascot), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Belajar Ejaan Bahasa Inggris'), findsOneWidget);
    expect(find.text('v${AppConstants.appVersion}'), findsOneWidget);

    // Pump animation forward
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text(AppConstants.appName), findsOneWidget);

    // Advance past navigation timer to avoid pending timers
    await tester.pump(const Duration(milliseconds: 1500));
  });
}
