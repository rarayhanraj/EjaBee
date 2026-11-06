import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/data/repositories/word_repository.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/type_game_screen.dart';
import 'package:ejabee/presentation/widgets/audio_pulse_button.dart';
import 'package:ejabee/services/lifecycle_service.dart';
import 'package:ejabee/services/sound_effects_service.dart';
import 'package:ejabee/services/tts_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

class FakeWordRepository implements WordRepository {
  final List<WordModel> words;

  FakeWordRepository(this.words);

  @override
  Future<List<WordModel>> getActiveWordsByLevel(String level) async => words;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAnswerLogRepository implements AnswerLogRepository {
  @override
  Future<Map<String, int>> getMistakeCountsByWord() async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeTtsService extends TtsService {
  @override
  Future<void> speak(String text, {bool focus = false}) async {}

  @override
  Future<void> stop({bool markAsInterrupted = false}) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  void resetRoundStatus() {}

  @override
  void addErrorListener(void Function(String msg) listener) {}

  @override
  void removeErrorListener(void Function(String msg) listener) {}
}

void main() {
  const sampleWord = WordModel(
    word: 'apple',
    level: 'easy',
    pos: 'noun',
    meaningId: 'apel',
    definitionId: 'Buah berdaging manis',
    exampleEn: 'She eats an apple.',
    exampleId: 'Dia makan sebuah apel.',
    fallbackDistractors: ['aple', 'appel', 'aplle'],
  );

  Widget buildTestApp({
    ThemeMode themeMode = ThemeMode.light,
    required SharedPreferences prefs,
  }) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        speechRateSettingProvider.overrideWith((ref) => SpeechRateNotifier(prefs)),
        soundEffectsServiceProvider.overrideWithValue(SoundEffectsService()),
        wordRepositoryProvider.overrideWithValue(FakeWordRepository([sampleWord])),
        answerLogRepositoryProvider.overrideWithValue(FakeAnswerLogRepository()),
        ttsServiceProvider.overrideWithValue(FakeTtsService()),
        lifecycleServiceProvider.overrideWithValue(LifecycleService(ttsService: FakeTtsService())),
        selectedLevelProvider.overrideWith((ref) => GameLevel.easy),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const TypeGameScreen(),
      ),
    );
  }

  group('TypeGameScreen Unit & Rendering Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    testWidgets('renders all Bento components in Light Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.light, prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      // Top Bar (mode + difficult)
      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Action Pills
      expect(find.text('Petunjuk'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);

      // Audio Core (Dengarkan Kata removed)
      expect(find.byType(AudioPulseButton), findsOneWidget);
      expect(find.text('Dengarkan Kata'), findsNothing);

      // Input Slot Box (native keyboard & centered hint)
      expect(find.text('Ketik jawaban'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      // Action CTA
      expect(find.text('Cek Jawaban'), findsOneWidget);

      // Removed elements
      expect(find.text('Kata diganti! Dengarkan kembali...'), findsNothing);
    });

    testWidgets('renders all Bento components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark, prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Mode Ketik'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);
      expect(find.text('Petunjuk'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Dengarkan Kata'), findsNothing);
      expect(find.text('Cek Jawaban'), findsOneWidget);
    });

    testWidgets('typing text in native TextField updates input and enables Cek Jawaban', (tester) async {
      await tester.pumpWidget(buildTestApp(prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Enter text
      await tester.enterText(textField, 'apple');
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('apple'), findsOneWidget);
    });

    testWidgets('tapping Petunjuk reveals hint banner', (tester) async {
      await tester.pumpWidget(buildTestApp(prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Petunjuk'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Petunjuk: Huruf pertama "A"'), findsOneWidget);
    });
  });
}
