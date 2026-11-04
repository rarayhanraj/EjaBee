import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/feedback_screen.dart';

void main() {
  const sampleWord = WordModel(
    word: 'accommodate',
    level: 'medium',
    pos: 'verb',
    meaningId: 'Menampung / Menyesuaikan',
    definitionId: 'Menyediakan tempat tinggal atau fasilitas yang memadai.',
    exampleEn: 'The hall can accommodate 500 guests.',
    exampleId: 'Gedung ini dapat menampung 500 tamu.',
    fallbackDistractors: ['accomodate', 'acomodate', 'acomodat'],
  );

  Widget buildFeedbackTestApp({
    required bool isCorrect,
    String? userInput,
    GameMode? mode,
    List<String>? options,
    ThemeMode themeMode = ThemeMode.light,
    VoidCallback? onNextWord,
    VoidCallback? onReplayAudio,
  }) {
    return ProviderScope(
      overrides: [
        if (mode != null) selectedModeProvider.overrideWith((ref) => mode),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: FeedbackScreen(
          isCorrect: isCorrect,
          word: sampleWord,
          userInput: userInput,
          mode: mode,
          options: options,
          autoAdvanceSeconds: 3,
          onNextWord: onNextWord ?? () {},
          onReplayAudio: onReplayAudio ?? () {},
        ),
      ),
    );
  }

  group('FeedbackScreen Unit & Rendering Tests', () {
    testWidgets('State A: renders Jawaban Benar in Light Mode', (tester) async {
      bool nextTriggered = false;
      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: true,
        userInput: 'accommodate',
        onNextWord: () => nextTriggered = true,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      // Header
      expect(find.text('Sesi Bermain'), findsOneWidget);

      // Badge Benar Sekali
      expect(find.text('Benar Sekali!'), findsOneWidget);

      // Kata target
      expect(find.text('ACCOMMODATE'), findsOneWidget);
      expect(find.text('VERB'), findsOneWidget);

      // Meaning & Definition
      expect(find.text('Menampung / Menyesuaikan'), findsOneWidget);
      expect(find.text('Menyediakan tempat tinggal atau fasilitas yang memadai.'), findsOneWidget);

      // Tap screen to trigger next
      await tester.tap(find.byType(GestureDetector).first);
      expect(nextTriggered, isTrue);
    });

    testWidgets('State A: renders Jawaban Benar in Dark Mode', (tester) async {
      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: true,
        themeMode: ThemeMode.dark,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Benar Sekali!'), findsOneWidget);
      expect(find.text('ACCOMMODATE'), findsOneWidget);
    });

    testWidgets('State B: renders Mode Ketik Salah correctly', (tester) async {
      bool nextTriggered = false;
      bool replayAudioTriggered = false;

      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: false,
        userInput: 'acomodate',
        mode: GameMode.type,
        onNextWord: () => nextTriggered = true,
        onReplayAudio: () => replayAudioTriggered = true,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      // Header
      expect(find.text('Sesi Bermain'), findsOneWidget);

      // Audio Replay Pill
      expect(find.text('Dengar Ulang'), findsOneWidget);
      await tester.tap(find.text('Dengar Ulang'));
      expect(replayAudioTriggered, isTrue);

      // Diff Rows
      expect(find.text('KETIKKAN KAMU'), findsOneWidget);
      expect(find.text('EJAAN BENAR'), findsOneWidget);
      expect(find.text('Kunci Jawaban'), findsOneWidget);

      // Meaning & Definition
      expect(find.text('accommodate'), findsOneWidget);
      expect(find.text('ARTI'), findsOneWidget);
      expect(find.text('Menampung / Menyesuaikan'), findsOneWidget);
      expect(find.text('DEFINISI'), findsOneWidget);
      expect(find.text('” CONTOH PENGGUNAAN'), findsOneWidget);
      expect(find.text('“The hall can accommodate 500 guests.”'), findsOneWidget);

      // Button Lanjut
      final lanjutBtn = find.text('Lanjut');
      expect(lanjutBtn, findsOneWidget);
      await tester.ensureVisible(lanjutBtn);
      await tester.tap(lanjutBtn);
      expect(nextTriggered, isTrue);
    });

    testWidgets('State C: renders Mode Pilihan Ganda Salah correctly', (tester) async {
      bool nextTriggered = false;
      bool replayAudioTriggered = false;

      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: false,
        userInput: 'accomodate',
        mode: GameMode.choice,
        options: ['accomodate', 'accommodate', 'acomodate', 'acomodat'],
        onNextWord: () => nextTriggered = true,
        onReplayAudio: () => replayAudioTriggered = true,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      // Header
      expect(find.text('Sesi Bermain'), findsOneWidget);

      // Audio hero instruction and tap replay
      expect(find.text('Dengarkan dan pilih ejaan yang benar'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      expect(replayAudioTriggered, isTrue);

      // 4 Outcome Option Cards
      expect(find.text('accomodate'), findsOneWidget); // user wrong choice
      expect(find.text('accommodate'), findsAtLeastNWidgets(1)); // correct answer
      expect(find.text('Benar'), findsOneWidget); // green badge on correct answer
      expect(find.text('acomodate'), findsOneWidget); // neutral option
      expect(find.text('acomodat'), findsOneWidget); // neutral option

      // Double Consonant / Spelling trap breakdown
      expect(find.text('cc'), findsOneWidget);
      expect(find.text('mm'), findsOneWidget);

      // Meaning & Example
      expect(find.text('ARTI'), findsOneWidget);
      expect(find.text('Menampung / Menyesuaikan'), findsOneWidget);

      // Button Lanjut
      final lanjutBtn = find.text('Lanjut');
      expect(lanjutBtn, findsOneWidget);
      await tester.ensureVisible(lanjutBtn);
      await tester.tap(lanjutBtn);
      expect(nextTriggered, isTrue);
    });
  });
}
