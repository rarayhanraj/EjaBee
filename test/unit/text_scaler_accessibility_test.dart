import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ejabee/core/theme/app_theme.dart';
import 'package:ejabee/data/models/stats_models.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/data/repositories/answer_log_repository.dart';
import 'package:ejabee/data/repositories/word_repository.dart';
import 'package:ejabee/domain/entities/game_session.dart';
import 'package:ejabee/presentation/providers/game_providers.dart';
import 'package:ejabee/presentation/screens/choice_game_screen.dart';
import 'package:ejabee/presentation/screens/feedback_screen.dart';
import 'package:ejabee/presentation/screens/home_screen.dart';
import 'package:ejabee/presentation/screens/level_selection_screen.dart';
import 'package:ejabee/presentation/screens/play_selection_screen.dart';
import 'package:ejabee/presentation/screens/settings_screen.dart';
import 'package:ejabee/presentation/screens/statistics_screen.dart';
import 'package:ejabee/presentation/screens/type_game_screen.dart';
import 'package:ejabee/services/audio_readiness_service.dart';
import 'package:ejabee/services/lifecycle_service.dart';
import 'package:ejabee/services/sound_effects_service.dart';
import 'package:ejabee/services/tts_service.dart';

class AccessibilityFakeWordRepo implements WordRepository {
  @override
  Future<Set<String>> getAllWordStrings() async => {'apple'};

  @override
  Future<List<WordModel>> getActiveWordsByLevel(String level) async {
    return const [
      WordModel(
        word: 'apple',
        level: 'easy',
        pos: 'noun',
        meaningId: 'apel',
        definitionId: 'Buah berdaging manis',
        exampleEn: 'She eats an apple.',
        exampleId: 'Dia makan sebuah apel.',
        fallbackDistractors: ['aple', 'appel', 'aplle'],
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class AccessibilityFakeLogRepo implements AnswerLogRepository {
  @override
  Future<Map<String, int>> getMistakeCountsByWord() async => {};

  Future<Map<String, dynamic>> getOverallStats() async {
    return {
      'total_answered': 150,
      'correct': 120,
      'wrong': 30,
      'accuracy': 80.0,
      'streak_days': 5,
    };
  }

  @override
  Future<Map<String, dynamic>> getOverallSummary() async {
    return {
      'total_answered': 150,
      'correct': 120,
      'wrong': 30,
      'skipped': 5,
      'accuracy': 80.0,
      'streak_days': 5,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getFrequentWrongWords({int limit = 10}) async {
    return [
      {'word': 'Silaturahmi', 'note': 'Baku: Silaturahim', 'wrong_count': 5},
    ];
  }

  @override
  Future<AccuracySummary> getAccuracySummary({required String mode, String? level}) async {
    return const AccuracySummary(
      correct: 120,
      wrong: 30,
      skipped: 5,
      answered: 150,
      accuracyPercentage: 80.0,
    );
  }

  @override
  Future<List<MasteredWordItem>> getMasteredWords({
    required String mode,
    String? level,
    int? limit,
  }) async {
    return const [
      MasteredWordItem(
        word: 'advantage',
        level: 'medium',
        meaningId: 'keuntungan',
        lastAnsweredAt: 1000,
      ),
    ];
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakeWords({
    required String mode,
    String? level,
    int? limit,
    Set<String>? excludedWords,
  }) async {
    return const [
      FrequentMistakeItem(
        word: 'initiative',
        level: 'medium',
        meaningId: 'inisiatif',
        wrongCount: 5,
        totalAttempts: 7,
      ),
    ];
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakesExcludingMastered({
    required String mode,
    String? level,
    int? limit,
  }) async {
    return const [
      FrequentMistakeItem(
        word: 'initiative',
        level: 'medium',
        meaningId: 'inisiatif',
        wrongCount: 5,
        totalAttempts: 7,
      ),
    ];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class AccessibilityFakeTts extends TtsService {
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
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Widget wrapScreenWith13xScaler(Widget screen) {
    return ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        speechRateSettingProvider.overrideWith((ref) => SpeechRateNotifier(prefs)),
        themeModeSettingProvider.overrideWith((ref) => ThemeModeNotifier(prefs)),
        wordRepositoryProvider.overrideWithValue(AccessibilityFakeWordRepo()),
        answerLogRepositoryProvider.overrideWithValue(AccessibilityFakeLogRepo()),
        ttsServiceProvider.overrideWithValue(AccessibilityFakeTts()),
        soundEffectsServiceProvider.overrideWithValue(SoundEffectsService()),
        lifecycleServiceProvider.overrideWithValue(LifecycleService(ttsService: AccessibilityFakeTts())),
        audioReadinessServiceProvider.overrideWithValue(
          AudioReadinessService(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            textScaler: TextScaler.linear(1.3),
          ),
          child: screen,
        ),
      ),
    );
  }

  group('Checklist Akhir: textScaler 1.3x Accessibility Safety Tests', () {
    testWidgets('HomeScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const HomeScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('PlaySelectionScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const PlaySelectionScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('LevelSelectionScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const LevelSelectionScreen(mode: GameMode.type)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('TypeGameScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const TypeGameScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ChoiceGameScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const ChoiceGameScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('FeedbackScreen renders all states without overflow at 1.3x text scale', (tester) async {
      const sampleWord = WordModel(
        word: 'apple',
        level: 'easy',
        pos: 'noun',
        meaningId: 'apel',
        definitionId: 'Buah manis',
        exampleEn: 'An apple a day.',
        exampleId: 'Satu apel sehari.',
        fallbackDistractors: ['aple', 'appel', 'aplle'],
      );

      // State Benar
      await tester.pumpWidget(wrapScreenWith13xScaler(
        FeedbackScreen(
          word: sampleWord,
          userInput: 'apple',
          isCorrect: true,
          mode: GameMode.type,
          onNextWord: () {},
          onReplayAudio: () {},
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      // State Ketik Salah
      await tester.pumpWidget(wrapScreenWith13xScaler(
        FeedbackScreen(
          word: sampleWord,
          userInput: 'aple',
          isCorrect: false,
          mode: GameMode.type,
          onNextWord: () {},
          onReplayAudio: () {},
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('StatisticsScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const StatisticsScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsScreen renders without overflow at 1.3x text scale', (tester) async {
      await tester.pumpWidget(wrapScreenWith13xScaler(const SettingsScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });
}
