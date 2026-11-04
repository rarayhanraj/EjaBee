import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/domain/logic/letter_diff_aligner.dart';

void main() {
  group('LetterDiffAligner Unit Tests (Tahap 8 / PRD §6.5)', () {
    test('Exact match detection produces correct status and 0 edit distance', () {
      final align = LetterDiffAligner.align(
        userInput: 'apple',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isTrue);
      expect(align.distance, equals(0));
      expect(align.feedbackTag, equals('Ejaan Tepat'));
      expect(align.userInputSegments.every((s) => s.type == DiffType.match), isTrue);
      expect(align.targetWordSegments.every((s) => s.type == DiffType.match), isTrue);
    });

    test('Case insensitivity and whitespace trimming', () {
      final align = LetterDiffAligner.align(
        userInput: '  Apple ',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isTrue);
      expect(align.distance, equals(0));
    });

    test('Detects missing letters with gap "_" in user row', () {
      final align = LetterDiffAligner.align(
        userInput: 'aple',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isFalse);
      expect(align.distance, equals(1));
      expect(align.hasMissingLetters, isTrue);
      expect(align.feedbackTag, equals('Kurang Huruf'));

      // In user row, gap placeholder '_' is inserted with type deletion
      final gapSegment = align.userInputSegments.firstWhere((s) => s.char == '_');
      expect(gapSegment.type, equals(DiffType.deletion));

      // In target row, the corresponding 'p' is highlighted as an error/difference
      final targetHighlight = align.targetWordSegments.where((s) => s.type != DiffType.match);
      expect(targetHighlight.isNotEmpty, isTrue);
    });

    test('Detects extra letters in user row', () {
      final align = LetterDiffAligner.align(
        userInput: 'appple',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isFalse);
      expect(align.distance, equals(1));
      expect(align.hasExtraLetters, isTrue);
      expect(align.feedbackTag, equals('Kelebihan Huruf'));

      // User row contains insertion segment
      final insertion = align.userInputSegments.firstWhere((s) => s.type == DiffType.insertion);
      expect(insertion.char, equals('p'));
    });

    test('Detects substituted letters', () {
      final align = LetterDiffAligner.align(
        userInput: 'apply',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isFalse);
      expect(align.distance, equals(1));
      expect(align.hasWrongLetters, isTrue);
      expect(align.feedbackTag, equals('Huruf Salah'));

      // 'y' in user input is marked as substitution
      final sub = align.userInputSegments.firstWhere((s) => s.type == DiffType.substitution);
      expect(sub.char, equals('y'));
    });

    test('Complex mixed difference alignment', () {
      final align = LetterDiffAligner.align(
        userInput: 'appel',
        targetWord: 'apple',
      );

      expect(align.isExactMatch, isFalse);
      expect(align.userInputSegments.length, equals(align.targetWordSegments.length));
      expect(align.feedbackTag, equals('Huruf Salah'));
    });
  });
}
