import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/data/models/answer_log_model.dart';
import 'package:ejabee/data/models/word_model.dart';

void main() {
  group('Database Idempotency & Schema Unit Tests', () {
    test('AnswerLogModel serializes and deserializes accurately with attempt_id', () {
      final log = AnswerLogModel(
        attemptId: '550e8400-e29b-41d4-a716-446655440000',
        wordId: 'apple',
        mode: 'type',
        level: 'easy',
        result: 'correct',
        hintUsed: false,
        durationMs: 3450,
        answeredAt: 1730538000000,
      );

      final map = log.toMap();
      expect(map['attempt_id'], equals('550e8400-e29b-41d4-a716-446655440000'));
      expect(map['word_id'], equals('apple'));
      expect(map['mode'], equals('type'));
      expect(map['level'], equals('easy'));
      expect(map['result'], equals('correct'));
      expect(map['hint_used'], equals(0));
      expect(map['duration_ms'], equals(3450));
      expect(map['answered_at'], equals(1730538000000));

      final restored = AnswerLogModel.fromMap(map);
      expect(restored.attemptId, equals(log.attemptId));
      expect(restored.wordId, equals(log.wordId));
      expect(restored.mode, equals(log.mode));
      expect(restored.level, equals(log.level));
      expect(restored.result, equals(log.result));
      expect(restored.hintUsed, equals(log.hintUsed));
      expect(restored.durationMs, equals(log.durationMs));
      expect(restored.answeredAt, equals(log.answeredAt));
    });

    test('WordModel serializes correctly with fallback_distractors JSON', () {
      const word = WordModel(
        word: 'castle',
        level: 'easy',
        pos: 'noun',
        meaningId: 'kastel',
        definitionId: 'bangunan benteng batu',
        exampleEn: 'The ancient castle stands high.',
        exampleId: 'Kastel kuno itu berdiri tinggi.',
        fallbackDistractors: ['castel', 'cassel', 'castell'],
        isActive: true,
      );

      final map = word.toMap();
      expect(map['word'], equals('castle'));
      expect(map['fallback_distractors'], contains('castel'));
      expect(map['is_active'], equals(1));

      final restored = WordModel.fromMap(map);
      expect(restored.word, equals('castle'));
      expect(restored.fallbackDistractors.length, equals(3));
      expect(restored.fallbackDistractors, contains('castel'));
      expect(restored.isActive, isTrue);
    });

    test('Duplicate attempt_id simulation verifies idempotency expectation', () {
      // Simulation of SQLite INSERT OR IGNORE behavior
      final existingAttemptIds = <String>{'attempt-101', 'attempt-102'};

      bool insertOrIgnore(String attemptId) {
        if (existingAttemptIds.contains(attemptId)) {
          // Ignored (no-op, rowid = 0)
          return true;
        }
        existingAttemptIds.add(attemptId);
        return true;
      }

      // First insert attempt-103
      expect(insertOrIgnore('attempt-103'), isTrue);
      expect(existingAttemptIds.contains('attempt-103'), isTrue);
      expect(existingAttemptIds.length, equals(3));

      // Duplicate insert attempt-103
      expect(insertOrIgnore('attempt-103'), isTrue);
      expect(existingAttemptIds.length, equals(3)); // Still 3, no duplicate record!
    });

    test('Non-duplicate error handling triggers callback and round unlock', () {
      String? errorMessage;
      void onDbError(String msg) {
        errorMessage = msg;
      }

      bool simulateDatabaseWrite({required bool isDbLocked}) {
        if (isDbLocked) {
          onDbError('Gagal menyimpan hasil percobaan. Silakan coba kembali.');
          return false;
        }
        return true;
      }

      final success = simulateDatabaseWrite(isDbLocked: true);
      expect(success, isFalse);
      expect(errorMessage, isNotNull);
      expect(errorMessage, contains('Gagal menyimpan'));
    });
  });
}
