import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/screens/level_selection_screen.dart';

void main() {
  Widget buildTestApp({
    GameMode mode = GameMode.type,
    ThemeMode themeMode = ThemeMode.light,
    ProviderContainer? container,
  }) {
    final app = MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: LevelSelectionScreen(mode: mode),
    );

    if (container != null) {
      return UncontrolledProviderScope(
        container: container,
        child: app,
      );
    }

    return ProviderScope(child: app);
  }

  group('LevelSelectionScreen Unit & Rendering Tests', () {
    testWidgets('renders all components in Light Mode for Mode Ketik', (tester) async {
      await tester.pumpWidget(buildTestApp(mode: GameMode.type, themeMode: ThemeMode.light));
      await tester.pumpAndSettle();

      // Top app bar
      expect(find.text('Pilih Tingkat Kesulitan'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Sub-bar mode pill
      expect(find.text('MODE: KETIK'), findsOneWidget);
      expect(find.byIcon(Icons.keyboard_rounded), findsOneWidget);

      // 3 Difficulty cards
      expect(find.text('Mudah'), findsOneWidget);
      expect(find.text('A1–A2'), findsOneWidget);
      expect(find.text('Kata dasar & ritme santai'), findsOneWidget);
      expect(find.byIcon(Icons.eco_rounded), findsOneWidget);

      expect(find.text('Sedang'), findsOneWidget);
      expect(find.text('B1–B2'), findsOneWidget);
      expect(find.text('Variasi pola & ejaan umum'), findsOneWidget);
      expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);

      expect(find.text('Sulit'), findsOneWidget);
      expect(find.text('C1–C2'), findsOneWidget);
      expect(find.text('Kosakata rumit & jebakan vokal'), findsOneWidget);
      expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);

      // Bottom CTA
      expect(find.text('Mulai Main'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

      // Checkmark on default selected level (Sedang)
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('renders all components in Dark Mode for Mode Pilihan Ganda', (tester) async {
      await tester.pumpWidget(buildTestApp(mode: GameMode.choice, themeMode: ThemeMode.dark));
      await tester.pumpAndSettle();

      expect(find.text('Pilih Tingkat Kesulitan'), findsOneWidget);
      expect(find.text('MODE: PILIHAN GANDA'), findsOneWidget);
      expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);

      expect(find.text('Mudah'), findsOneWidget);
      expect(find.text('Sedang'), findsOneWidget);
      expect(find.text('Sulit'), findsOneWidget);
      expect(find.text('Mulai Main'), findsOneWidget);
    });

    testWidgets('tapping card updates level selection', (tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // Tap Mudah
      await tester.tap(find.text('Mudah'));
      await tester.pumpAndSettle();

      // Checkmark should still exist (now on Mudah)
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Tap Sulit
      await tester.tap(find.text('Sulit'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });
  });
}
