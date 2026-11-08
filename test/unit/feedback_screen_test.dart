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

      // Header (mode + difficult)
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);

      // Badge Benar
      expect(find.text('Benar!'), findsOneWidget);

      // Kata target
      expect(find.text('ACCOMMODATE'), findsOneWidget);
      expect(find.text('VERB'), findsOneWidget);

      // Meaning & Definition & Example
      expect(find.text('Menampung / Menyesuaikan'), findsOneWidget);
      expect(find.text('Menyediakan tempat tinggal atau fasilitas yang memadai.'), findsOneWidget);
      expect(find.textContaining('The hall can'), findsOneWidget);

      // Button Lanjut terlihat dan dapat ditekan
      expect(find.text('Lanjut'), findsOneWidget);

      // Tap screen to trigger next
      await tester.tap(find.byType(GestureDetector).first);
      expect(nextTriggered, isTrue);
    });

    testWidgets('State A: tapping button Lanjut triggers onNextWord', (tester) async {
      bool nextTriggered = false;
      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: true,
        userInput: 'accommodate',
        onNextWord: () => nextTriggered = true,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      final lanjutBtn = find.text('Lanjut');
      expect(lanjutBtn, findsOneWidget);
      await tester.ensureVisible(lanjutBtn);
      await tester.tap(lanjutBtn);
      expect(nextTriggered, isTrue);
    });

    testWidgets('State A: renders Jawaban Benar in Dark Mode', (tester) async {
      await tester.pumpWidget(buildFeedbackTestApp(
        isCorrect: true,
        themeMode: ThemeMode.dark,
      ));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Benar!'), findsOneWidget);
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
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);

      // Audio Replay Pill
      expect(find.text('Dengar Ulang'), findsOneWidget);
      await tester.tap(find.text('Dengar Ulang'));
      expect(replayAudioTriggered, isTrue);

      // Diff Rows
      expect(find.text('KETIKAN KAMU'), findsOneWidget);
      expect(find.text('EJAAN BENAR'), findsOneWidget);
      expect(find.text('Kunci Jawaban'), findsOneWidget);

      // Meaning & Definition
      expect(find.text('accommodate'), findsOneWidget);
      expect(find.text('ARTI'), findsOneWidget);
      expect(find.text('Menampung / Menyesuaikan'), findsOneWidget);
      expect(find.text('DEFINISI'), findsOneWidget);
      expect(find.text('” CONTOH PENGGUNAAN'), findsNothing);
      expect(find.textContaining('The hall can'), findsOneWidget);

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
      expect(find.text('Pilihan Ganda'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);

      // Tap replay audio
      await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
      expect(replayAudioTriggered, isTrue);

      // 4 Outcome Option Cards
      expect(find.text('accomodate'), findsOneWidget); // user wrong choice
      expect(find.text('accommodate'), findsAtLeastNWidgets(1)); // correct answer
      expect(find.text('acomodate'), findsOneWidget); // neutral option
      expect(find.text('acomodat'), findsOneWidget); // neutral option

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

    testWidgets('renders valid IPA phonetics with slashes when ipa field is present', (tester) async {
      const wordWithIpa = WordModel(
        word: 'castle',
        level: 'easy',
        pos: 'noun',
        meaningId: 'kastel',
        definitionId: 'bangunan benteng batu',
        exampleEn: 'The ancient castle stands high.',
        exampleId: 'Kastel kuno itu berdiri tinggi.',
        fallbackDistractors: ['castel', 'cassel'],
        ipa: 'ˈkæsəl',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedModeProvider.overrideWith((ref) => GameMode.type),
            selectedLevelProvider.overrideWith((ref) => GameLevel.easy),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: FeedbackScreen(
              isCorrect: true,
              word: wordWithIpa,
              mode: GameMode.type,
              onNextWord: () {},
              onReplayAudio: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Should display genuine IPA with slashes
      expect(find.text('/ˈkæsəl/'), findsOneWidget);
      // Must not display raw spelling with slashes
      expect(find.text('/castle/'), findsNothing);
    });

    testWidgets('hides phonetic element and never falls back to raw spelling when ipa is null', (tester) async {
      const wordWithoutIpa = WordModel(
        word: 'hedonist',
        level: 'hard',
        pos: 'noun',
        meaningId: 'hedonis',
        definitionId: 'orang yang mengejar kenikmatan semata',
        exampleEn: 'He is a known hedonist.',
        exampleId: 'Dia dikenal sebagai seorang hedonis.',
        fallbackDistractors: ['hedonis', 'hedonyst'],
        ipa: null,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedModeProvider.overrideWith((ref) => GameMode.type),
            selectedLevelProvider.overrideWith((ref) => GameLevel.hard),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: FeedbackScreen(
              isCorrect: true,
              word: wordWithoutIpa,
              mode: GameMode.type,
              onNextWord: () {},
              onReplayAudio: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      // Must NOT display spelling with slashes /hedonist/
      expect(find.text('/hedonist/'), findsNothing);
      expect(find.text('/null/'), findsNothing);
    });
  });
}
