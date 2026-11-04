import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/utils/stopwatch_tracker.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/domain/logic/attempt_lock_state_machine.dart';
import 'package:ejabee/domain/logic/distractor_generator.dart';
import 'package:ejabee/domain/logic/letter_diff_aligner.dart';
import 'package:ejabee/domain/logic/word_selector.dart';

void main() {
  group('Pure Logic Core Engine Unit Tests (Tahap 4)', () {
    test('WordSelector calculates adaptive window size correctly', () {
      final sampleWords = List.generate(
        25,
        (i) => WordModel(
          word: 'word$i',
          level: 'easy',
          pos: 'noun',
          meaningId: 'arti $i',
          definitionId: 'definisi $i',
          exampleEn: 'Example $i',
          exampleId: 'Contoh $i',
          fallbackDistractors: ['d1', 'd2', 'd3'],
        ),
      );

      final selector = WordSelector(wordsPool: sampleWords);
      // min(10, 25 ~/ 2) = min(10, 12) = 10
      expect(selector.windowSize, equals(10));

      final smallWords = sampleWords.sublist(0, 6);
      final smallSelector = WordSelector(wordsPool: smallWords);
      // min(10, 6 ~/ 2) = 3
      expect(smallSelector.windowSize, equals(3));
    });

    test('WordSelector performs gradual FIFO relaxation when all candidates are in window', () {
      final sampleWords = [
        const WordModel(word: 'cat', level: 'easy', pos: 'n', meaningId: 'kucing', definitionId: 'hewan kucing', exampleEn: 'A cat.', exampleId: 'Seekor kucing.', fallbackDistractors: ['catt', 'caat', 'kat']),
        const WordModel(word: 'dog', level: 'easy', pos: 'n', meaningId: 'anjing', definitionId: 'hewan anjing', exampleEn: 'A dog.', exampleId: 'Seekor anjing.', fallbackDistractors: ['dogg', 'doog', 'dok']),
        const WordModel(word: 'cow', level: 'easy', pos: 'n', meaningId: 'sapi', definitionId: 'hewan sapi', exampleEn: 'A cow.', exampleId: 'Seekor sapi.', fallbackDistractors: ['coww', 'coow', 'kow']),
      ];

      // Pool size 3 => window size min(10, 3 ~/ 2) = 1
      final selector = WordSelector(wordsPool: sampleWords);
      expect(selector.windowSize, equals(1));

      final first = selector.nextWord();
      expect(first, isNotNull);
      expect(selector.recentWords.contains(first!.word), isTrue);

      final second = selector.nextWord();
      expect(second, isNotNull);
      // second must not be first because of window size 1
      expect(second!.word, isNot(equals(first.word)));
    });

    test('LetterDiffAligner accurately produces dual-row visual alignment', () {
      final alignment = LetterDiffAligner.align(
        userInput: 'appel',
        targetWord: 'apple',
      );

      expect(alignment.isExactMatch, isFalse);
      expect(alignment.distance, equals(2));
      expect(alignment.userInputSegments.isNotEmpty, isTrue);
      expect(alignment.targetWordSegments.isNotEmpty, isTrue);

      // 'a', 'p' are matches
      expect(alignment.userInputSegments[0].char, equals('a'));
      expect(alignment.userInputSegments[0].type, equals(DiffType.match));
      expect(alignment.userInputSegments[1].char, equals('p'));
      expect(alignment.userInputSegments[1].type, equals(DiffType.match));

      // Test with missing letter (gap '_')
      final gapAlign = LetterDiffAligner.align(
        userInput: 'aple',
        targetWord: 'apple',
      );
      expect(gapAlign.hasMissingLetters, isTrue);
      expect(gapAlign.userInputSegments.any((s) => s.char == '_' && s.type == DiffType.deletion), isTrue);
      expect(gapAlign.feedbackTag, equals('Kurang Huruf'));
    });

    test('DistractorGenerator produces exactly 3 unique distractors and 4 shuffled options', () {
      const word = WordModel(
        word: 'lantern',
        level: 'easy',
        pos: 'noun',
        meaningId: 'lentera',
        definitionId: 'lampu penerang',
        exampleEn: 'He carried a lantern.',
        exampleId: 'Dia membawa lentera.',
        fallbackDistractors: ['lanter', 'latern', 'lanthern'],
      );

      final generator = DistractorGenerator();
      final distractors = generator.generateDistractors(word);

      expect(distractors.length, equals(3));
      expect(distractors.toSet().length, equals(3));
      for (final d in distractors) {
        expect(d, isNot(equals('lantern')));
      }

      final options = generator.createShuffledOptions(word);
      expect(options.length, equals(4));
      expect(options.contains('lantern'), isTrue);
      expect(options.toSet().length, equals(4)); // Exactly 4 unique options!
    });

    test('StopwatchTracker measures time and supports pause/resume without resetting elapsedMs', () async {
      final tracker = StopwatchTracker();
      tracker.start();
      expect(tracker.isRunning, isTrue);

      await Future.delayed(const Duration(milliseconds: 30));
      tracker.pause();
      expect(tracker.isRunning, isFalse);
      final pausedMs = tracker.elapsedMs;

      // Ensure time does not advance while paused
      await Future.delayed(const Duration(milliseconds: 30));
      expect(tracker.elapsedMs, equals(pausedMs));

      // Resume timing
      tracker.resume();
      expect(tracker.isRunning, isTrue);

      await Future.delayed(const Duration(milliseconds: 20));
      final finalMs = tracker.stop();
      expect(tracker.isRunning, isFalse);
      expect(finalMs, greaterThanOrEqualTo(pausedMs));
    });

    test('AttemptLockStateMachine manages attempt_id, synchronous locking, and transition guard', () {
      final sm = AttemptLockStateMachine();
      final initialAttemptId = sm.currentAttemptId;
      expect(initialAttemptId.isNotEmpty, isTrue);
      expect(sm.isLocked, isFalse);
      expect(sm.hasTransitioned, isFalse);

      // First input: lock is successfully acquired
      final lock1 = sm.lockRound();
      expect(lock1, isTrue);
      expect(sm.isLocked, isTrue);

      // Second input while locked: rejected / ignored
      final lock2 = sm.lockRound();
      expect(lock2, isFalse);

      // Unlock for error retry
      sm.unlockRound();
      expect(sm.isLocked, isFalse);

      // Lock again
      expect(sm.lockRound(), isTrue);

      // First transition call succeeds
      expect(sm.tryTransitionToNext(), isTrue);
      expect(sm.hasTransitioned, isTrue);

      // Second transition call (e.g. concurrent tap and timer finish) rejected
      expect(sm.tryTransitionToNext(), isFalse);

      // Starting new round generates fresh attempt_id and resets lock
      sm.startNewRound();
      expect(sm.currentAttemptId, isNot(equals(initialAttemptId)));
      expect(sm.isLocked, isFalse);
      expect(sm.hasTransitioned, isFalse);
    });
  });
}
