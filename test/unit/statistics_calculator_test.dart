import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/domain/logic/statistics_calculator.dart';

void main() {
  group('StatisticsCalculator Unit Tests (Tahap 8 / PRD §6.8 & §12)', () {
    test('Initial state with 0 attempts returns null accuracy and displays "—"', () {
      final accuracy = StatisticsCalculator.calculateAccuracy(correct: 0, wrong: 0);
      expect(accuracy, isNull);
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('—'));
    });

    test('Skipped attempts alone do not count as answered and display "—"', () {
      final accuracy = StatisticsCalculator.calculateAccuracy(
        correct: 0,
        wrong: 0,
        skipped: 15,
      );
      expect(accuracy, isNull);
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('—'));
    });

    test('Computes 100% accuracy when all answered attempts are correct', () {
      final accuracy = StatisticsCalculator.calculateAccuracy(
        correct: 10,
        wrong: 0,
        skipped: 2,
      );
      expect(accuracy, equals(100.0));
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('100%'));
    });

    test('Computes 0% accuracy when all answered attempts are wrong', () {
      final accuracy = StatisticsCalculator.calculateAccuracy(
        correct: 0,
        wrong: 5,
        skipped: 3,
      );
      expect(accuracy, equals(0.0));
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('0%'));
    });

    test('Formula accuracy = (Benar / (Benar + Salah)) * 100% ignores skipped completely', () {
      // 3 correct, 1 wrong, 10 skipped
      // answered = 3 + 1 = 4
      // accuracy = (3 / 4) * 100 = 75.0%
      final accuracy = StatisticsCalculator.calculateAccuracy(
        correct: 3,
        wrong: 1,
        skipped: 10,
      );
      expect(accuracy, equals(75.0));
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('75%'));
    });

    test('Rounds correctly to nearest percentage in formatting', () {
      // 2 correct, 1 wrong -> 66.666...% -> '67%'
      final accuracy = StatisticsCalculator.calculateAccuracy(
        correct: 2,
        wrong: 1,
      );
      expect(accuracy, closeTo(66.67, 0.01));
      expect(StatisticsCalculator.formatAccuracy(accuracy), equals('67%'));
    });
  });
}
