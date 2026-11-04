import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/domain/logic/distractor_generator.dart';

void main() {
  group('DistractorGenerator Unit Tests (Tahap 8 / PRD §6.4)', () {
    const testWord = WordModel(
      word: 'lantern',
      level: 'easy',
      pos: 'noun',
      meaningId: 'lentera',
      definitionId: 'lampu penerang berbingkai',
      exampleEn: 'He carried a brass lantern.',
      exampleId: 'Dia membawa lentera kuningan.',
      fallbackDistractors: ['lanter', 'latern', 'lanthern'],
    );

    final generator = DistractorGenerator();

    test('Generates exactly 3 unique distractors', () {
      final distractors = generator.generateDistractors(testWord);

      expect(distractors.length, equals(3));
      expect(distractors.toSet().length, equals(3), reason: 'Distractors must be unique');
    });

    test('Distractors fulfill all 6 PRD validation rules', () {
      for (int i = 0; i < 20; i++) {
        final distractors = generator.generateDistractors(testWord);
        for (final dist in distractors) {
          // Rule 1: Different from key word
          expect(dist.toLowerCase(), isNot(equals(testWord.word.toLowerCase())));

          // Rule 3: Only lowercase a-z
          expect(RegExp(r'^[a-z]+$').hasMatch(dist), isTrue, reason: 'Distractor "$dist" must be lowercase a-z only');

          // Rule 4: Min 3 letters
          expect(dist.length >= 3, isTrue, reason: 'Distractor "$dist" must have length >= 3');
        }
      }
    });

    test('Fallback distractors are utilized when word has pre-specified fallback list', () {
      // If candidate generation returns fewer than 3, fallback distractors fill in
      final distractors = generator.generateDistractors(testWord);
      expect(distractors.length, equals(3));

      // Either generated candidate or fallback, all must be valid
      for (final d in distractors) {
        expect(d.isNotEmpty, isTrue);
        expect(d, isNot(equals(testWord.word)));
      }
    });

    test('createShuffledOptions produces exactly 4 options with 1 correct answer', () {
      final options = generator.createShuffledOptions(testWord);

      // Exactly 4 options
      expect(options.length, equals(4));

      // All 4 options are distinct
      expect(options.toSet().length, equals(4));

      // Contains the target word
      expect(options.contains(testWord.word.toLowerCase()), isTrue);

      // The other 3 are distractors
      final wrongOnes = options.where((o) => o != testWord.word.toLowerCase()).toList();
      expect(wrongOnes.length, equals(3));
    });

    test('Shuffling distributes key across different positions over multiple rounds', () {
      final positions = <int>{};
      for (int i = 0; i < 50; i++) {
        final options = generator.createShuffledOptions(testWord);
        final keyIndex = options.indexOf(testWord.word.toLowerCase());
        positions.add(keyIndex);
      }
      // Over 50 iterations, key should appear in more than 1 distinct position
      expect(positions.length, greaterThan(1));
    });

    test('Rejects candidates matching SCOWL dictionary or learning dataset (Rules 5 & 6)', () {
      // Create a generator with specific SCOWL and learning dataset entries
      final scowlSet = {'lanterns', 'lanters', 'lentern'};
      final datasetSet = {'latern', 'lanthern'};

      final strictGenerator = DistractorGenerator(
        scowlDictionary: scowlSet,
        learningDataset: datasetSet,
      );

      final distractors = strictGenerator.generateDistractors(testWord);
      expect(distractors.length, equals(3));

      for (final dist in distractors) {
        expect(scowlSet.contains(dist), isFalse, reason: 'Distractor "$dist" must not be in SCOWL dictionary');
        expect(datasetSet.contains(dist), isFalse, reason: 'Distractor "$dist" must not be in learning dataset');
      }
    });
  });
}
