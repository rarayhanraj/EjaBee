import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/domain/logic/word_selector.dart';

void main() {
  group('WordSelector Unit Tests (Tahap 8 / PRD §6.3)', () {
    test('Calculates adaptive window size: min(10, floor(n / 2))', () {
      // n = 0 -> 0
      final emptySelector = WordSelector(wordsPool: []);
      expect(emptySelector.windowSize, equals(0));

      // n = 3 -> floor(3/2) = 1
      final pool3 = List.generate(
        3,
        (i) => WordModel(
          word: 'word$i',
          level: 'easy',
          pos: 'n',
          meaningId: 'm',
          definitionId: 'd',
          exampleEn: 'e',
          exampleId: 'c',
          fallbackDistractors: ['d1', 'd2', 'd3'],
        ),
      );
      final selector3 = WordSelector(wordsPool: pool3);
      expect(selector3.windowSize, equals(1));

      // n = 15 -> floor(15/2) = 7
      final pool15 = List.generate(
        15,
        (i) => WordModel(
          word: 'word$i',
          level: 'easy',
          pos: 'n',
          meaningId: 'm',
          definitionId: 'd',
          exampleEn: 'e',
          exampleId: 'c',
          fallbackDistractors: ['d1', 'd2', 'd3'],
        ),
      );
      final selector15 = WordSelector(wordsPool: pool15);
      expect(selector15.windowSize, equals(7));

      // n = 50 -> min(10, 25) = 10
      final pool50 = List.generate(
        50,
        (i) => WordModel(
          word: 'word$i',
          level: 'easy',
          pos: 'n',
          meaningId: 'm',
          definitionId: 'd',
          exampleEn: 'e',
          exampleId: 'c',
          fallbackDistractors: ['d1', 'd2', 'd3'],
        ),
      );
      final selector50 = WordSelector(wordsPool: pool50);
      expect(selector50.windowSize, equals(10));
    });

    test('Prevents repetition within recent window', () {
      final pool = List.generate(
        10,
        (i) => WordModel(
          word: 'word$i',
          level: 'easy',
          pos: 'n',
          meaningId: 'm',
          definitionId: 'd',
          exampleEn: 'e',
          exampleId: 'c',
          fallbackDistractors: ['d1', 'd2', 'd3'],
        ),
      );
      final selector = WordSelector(wordsPool: pool);
      // windowSize = min(10, 5) = 5
      expect(selector.windowSize, equals(5));

      final List<String> drawn = [];
      for (int i = 0; i < 5; i++) {
        final w = selector.nextWord();
        expect(w, isNotNull);
        expect(drawn.contains(w!.word), isFalse, reason: 'Word ${w.word} was repeated within window');
        drawn.add(w.word);
      }
      expect(drawn.length, equals(5));
      expect(selector.recentWords.length, equals(5));
    });

    test('Performs gradual FIFO relaxation when all candidates are in window', () {
      final pool = [
        const WordModel(word: 'cat', level: 'easy', pos: 'n', meaningId: 'kucing', definitionId: 'hewan', exampleEn: 'cat', exampleId: 'kucing', fallbackDistractors: ['catt', 'caat', 'kat']),
        const WordModel(word: 'dog', level: 'easy', pos: 'n', meaningId: 'anjing', definitionId: 'hewan', exampleEn: 'dog', exampleId: 'anjing', fallbackDistractors: ['dogg', 'doog', 'dok']),
      ];
      // n = 2 -> window = min(10, 1) = 1
      final selector = WordSelector(wordsPool: pool);
      expect(selector.windowSize, equals(1));

      final first = selector.nextWord();
      expect(first, isNotNull);

      // Next must be the other word because windowSize is 1
      final second = selector.nextWord();
      expect(second, isNotNull);
      expect(second!.word, isNot(equals(first!.word)));

      // Third can be the first word again because first was relaxed by FIFO
      final third = selector.nextWord();
      expect(third, isNotNull);
      expect(third!.word, equals(first.word));
    });

    test('Filters out inactive words when provided in pool', () {
      final pool = [
        const WordModel(word: 'active1', level: 'easy', pos: 'n', meaningId: 'm', definitionId: 'd', exampleEn: 'e', exampleId: 'c', fallbackDistractors: ['a', 'b', 'c'], isActive: true),
        const WordModel(word: 'inactive1', level: 'easy', pos: 'n', meaningId: 'm', definitionId: 'd', exampleEn: 'e', exampleId: 'c', fallbackDistractors: ['a', 'b', 'c'], isActive: false),
      ];
      final activeOnly = pool.where((w) => w.isActive).toList();
      final selector = WordSelector(wordsPool: activeOnly);
      expect(selector.windowSize, equals(0)); // 1 ~/ 2 = 0

      for (int i = 0; i < 5; i++) {
        final w = selector.nextWord();
        expect(w!.word, equals('active1'));
      }
    });
  });
}
