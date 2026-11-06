import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/models/answer_log_model.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/data/repositories/word_repository.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/choice_game_screen.dart';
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
  final List<AnswerLogModel> loggedAnswers = [];

  @override
  Future<Map<String, int>> getMistakeCountsByWord() async => {};

  @override
  Future<bool> logAnswer(AnswerLogModel log, {void Function(String msg)? onDatabaseError}) async {
    loggedAnswers.add(log);
    return true;
  }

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
    FakeAnswerLogRepository? logRepo,
  }) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        speechRateSettingProvider.overrideWith((ref) => SpeechRateNotifier(prefs)),
        soundEffectsServiceProvider.overrideWithValue(SoundEffectsService()),
        wordRepositoryProvider.overrideWithValue(FakeWordRepository([sampleWord])),
        answerLogRepositoryProvider.overrideWithValue(logRepo ?? FakeAnswerLogRepository()),
        ttsServiceProvider.overrideWithValue(FakeTtsService()),
        lifecycleServiceProvider.overrideWithValue(LifecycleService(ttsService: FakeTtsService())),
        selectedLevelProvider.overrideWith((ref) => GameLevel.easy),
        scowlDictionaryProvider.overrideWith((ref) => Future.value(<String>{'apple', 'aple', 'appel', 'aplle'})),
        learningDatasetProvider.overrideWith((ref) => Future.value(<String>{'apple', 'aple', 'appel', 'aplle'})),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const ChoiceGameScreen(),
      ),
    );
  }

  group('ChoiceGameScreen Unit & Rendering Tests', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    testWidgets('renders all Bento components in Light Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.light, prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      // Top Bar (mode + difficult)
      expect(find.text('Pilihan Ganda'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      // Action Pills
      expect(find.text('Petunjuk'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);

      // Audio Core (Dengarkan Kata label removed)
      expect(find.byType(AudioPulseButton), findsOneWidget);
      expect(find.text('Dengarkan Kata'), findsNothing);

      // Prompt Label
      expect(find.text('Pilih ejaan yang tepat'), findsOneWidget);

      // 4 Option letter badges A, B, C, D
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);

      // Word apple should be present in one of the options
      expect(find.text('apple'), findsOneWidget);
    });

    testWidgets('renders all Bento components in Dark Mode', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.dark, prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Pilihan Ganda'), findsOneWidget);
      expect(find.text('Mudah'), findsOneWidget);
      expect(find.text('Pilih ejaan yang tepat'), findsOneWidget);
      expect(find.text('Dengarkan Kata'), findsNothing);
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('triggering hint eliminates 1 wrong distractor', (tester) async {
      await tester.pumpWidget(buildTestApp(themeMode: ThemeMode.light, prefs: prefs));
      await tester.pump(const Duration(milliseconds: 300));

      // Tap hint button
      final hintButton = find.text('Petunjuk');
      expect(hintButton, findsOneWidget);
      await tester.tap(hintButton);
      await tester.pump(const Duration(milliseconds: 100));

      // After hint, 1 option is eliminated and styled with lineThrough
      final texts = tester.widgetList<Text>(find.byType(Text));
      final eliminatedText = texts.where((t) => t.style?.decoration == TextDecoration.lineThrough);
      expect(eliminatedText.length, 1);

      // Tapping hint again does nothing (already used)
      await tester.tap(hintButton);
      await tester.pump(const Duration(milliseconds: 100));
      final textsAfter = tester.widgetList<Text>(find.byType(Text));
      final eliminatedTextAfter = textsAfter.where((t) => t.style?.decoration == TextDecoration.lineThrough);
      expect(eliminatedTextAfter.length, 1);
    });

    testWidgets('triggering skip logs skipped attempt and moves to next round', (tester) async {
      final fakeLogRepo = FakeAnswerLogRepository();
      await tester.pumpWidget(buildTestApp(
        themeMode: ThemeMode.light,
        prefs: prefs,
        logRepo: fakeLogRepo,
      ));
      await tester.pump(const Duration(milliseconds: 300));

      final skipButton = find.text('Lewati');
      expect(skipButton, findsOneWidget);
      await tester.tap(skipButton);
      await tester.pump(const Duration(milliseconds: 300));

      expect(fakeLogRepo.loggedAnswers.length, 1);
      expect(fakeLogRepo.loggedAnswers.first.result, AttemptResult.skipped.id);
    });
  });
}
