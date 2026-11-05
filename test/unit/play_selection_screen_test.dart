import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/play_selection_screen.dart';

void main() {
  Widget buildTestApp({ThemeMode themeMode = ThemeMode.light}) {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const PlaySelectionScreen(),
      ),
    );
  }

  group('PlaySelectionScreen Unit & Rendering Tests', () {
    testWidgets('renders all components in Light Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // Top app bar
      expect(find.text('Pilih Mode'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Stepper pill removed per v3.1.0
      expect(find.text('LANGKAH 1 DARI 2'), findsNothing);

      // Mode Ketik Card
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Susun huruf satu per satu'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_rounded), findsOneWidget);

      // Pilihan Ganda Card
      expect(find.text('Pilihan Ganda'), findsOneWidget);
      expect(find.text('Tebak ejaan yang paling tepat'), findsOneWidget);
      expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);
    });

    testWidgets('renders all components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Mode'), findsOneWidget);
      expect(find.text('LANGKAH 1 DARI 2'), findsNothing);
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Pilihan Ganda'), findsOneWidget);
    });

    testWidgets('tapping Mode Ketik updates selectedModeProvider', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const PlaySelectionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mode Ketik'));
      await tester.pumpAndSettle();

      expect(container.read(selectedModeProvider), equals(GameMode.type));
    });

    testWidgets('tapping Pilihan Ganda updates selectedModeProvider', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const PlaySelectionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pilihan Ganda'));
      await tester.pumpAndSettle();

      expect(container.read(selectedModeProvider), equals(GameMode.choice));
    });
  });
}
