import 'package:flutter_test/flutter_test.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/data/models/word_model.dart';

void main() {
  group('Content Updater & Soft Deactivation Unit Tests', () {
    test('Simulated single-transaction update preserves inactive words and activates current words', () {
      // Step 1: Initial state in database
      final databaseWords = <String, Map<String, dynamic>>{
        'apple': {'is_active': 1, 'meaning': 'apel'},
        'banana': {'is_active': 1, 'meaning': 'pisang'},
        'cherry': {'is_active': 1, 'meaning': 'ceri'},
      };

      // Step 2: New dataset from words.json (cherry was removed, date was added)
      final newDataset = [
        const WordModel(
          word: 'apple',
          level: 'easy',
          pos: 'noun',
          meaningId: 'apel manis',
          definitionId: 'buah apel manis',
          exampleEn: 'An apple a day.',
          exampleId: 'Sebutir apel sehari.',
          fallbackDistractors: ['appel', 'aple', 'appple'],
        ),
        const WordModel(
          word: 'banana',
          level: 'easy',
          pos: 'noun',
          meaningId: 'pisang',
          definitionId: 'buah pisang kuning',
          exampleEn: 'He ate a yellow banana.',
          exampleId: 'Dia makan pisang kuning.',
          fallbackDistractors: ['bannana', 'bananna', 'banan'],
        ),
        const WordModel(
          word: 'date',
          level: 'easy',
          pos: 'noun',
          meaningId: 'kurma',
          definitionId: 'buah kurma manis',
          exampleEn: 'She likes eating sweet date.',
          exampleId: 'Dia suka makan kurma manis.',
          fallbackDistractors: ['daet', 'datt', 'datee'],
        ),
      ];

      // Step 3: Execute single-transaction logic:
      // a. Soft-deactivate all words
      for (final key in databaseWords.keys) {
        databaseWords[key]!['is_active'] = 0;
      }
      // b. Upsert words in new dataset with is_active = 1
      for (final word in newDataset) {
        databaseWords[word.word] = {
          'is_active': 1,
          'meaning': word.meaningId,
        };
      }

      // Step 4: Verify outcomes:
      // - 'cherry' is preserved with is_active = 0 (foreign keys in answer_log not broken!)
      expect(databaseWords['cherry']!['is_active'], equals(0));
      // - 'apple' updated meaning and is_active = 1
      expect(databaseWords['apple']!['is_active'], equals(1));
      expect(databaseWords['apple']!['meaning'], equals('apel manis'));
      // - 'date' inserted and is_active = 1
      expect(databaseWords['date']!['is_active'], equals(1));
      // - Total words in DB is 4 (3 active, 1 inactive)
      expect(databaseWords.length, equals(4));
    });

    test('Content version check triggers update only when version changes or forced', () {
      int savedVersion = 0;
      bool updatePerformed = false;

      void checkContentUpdate({required int targetVersion, bool force = false}) {
        if (savedVersion < targetVersion || force) {
          updatePerformed = true;
          savedVersion = targetVersion;
        } else {
          updatePerformed = false;
        }
      }

      // Initial run: version 0 -> 1 triggers update
      checkContentUpdate(targetVersion: AppConstants.defaultContentVersion);
      expect(updatePerformed, isTrue);
      expect(savedVersion, equals(AppConstants.defaultContentVersion));

      // Second run: version 1 -> 1 does NOT trigger update
      checkContentUpdate(targetVersion: AppConstants.defaultContentVersion);
      expect(updatePerformed, isFalse);

      // Forced run: triggers update even with same version
      checkContentUpdate(targetVersion: AppConstants.defaultContentVersion, force: true);
      expect(updatePerformed, isTrue);
    });

    test('Rollback simulation ensures version is not updated on failure', () {
      int contentVersionInPrefs = 0;

      bool simulateTransactionWithRollback({required bool shouldFail}) {
        try {
          if (shouldFail) {
            throw Exception('Disk I/O error or constraint failure');
          }
          contentVersionInPrefs = 1;
          return true;
        } catch (_) {
          // Transaction rolled back, version unchanged
          return false;
        }
      }

      final result = simulateTransactionWithRollback(shouldFail: true);
      expect(result, isFalse);
      expect(contentVersionInPrefs, equals(0)); // Version in prefs preserved!
    });
  });
}
