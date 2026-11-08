import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/data/database/app_database.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Database v2 -> v3 Migration & Index Verification (Tahap 1)', () {
    late Directory tempDir;
    late String testDbPath;
    AppDatabase? currentAppDb;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ejabee_v3_migration_test_');
      testDbPath = p.join(tempDir.path, 'test_ejabee_v3.db');
      currentAppDb = null;
    });

    tearDown(() async {
      if (currentAppDb != null) {
        await currentAppDb!.close();
      }
      if (tempDir.existsSync()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (_) {}
      }
    });

    test('Migrates existing v2 database with user answer history to v3 without data loss', () async {
      // 1. Setup an existing v2 database
      final v2Db = await openDatabase(
        testDbPath,
        version: 2,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          // Schema v2 as in production
          await db.execute('''
            CREATE TABLE words (
              word TEXT PRIMARY KEY,
              level TEXT NOT NULL,
              pos TEXT NOT NULL,
              meaning_id TEXT NOT NULL,
              definition_id TEXT NOT NULL,
              example_en TEXT NOT NULL,
              example_id TEXT NOT NULL,
              fallback_distractors TEXT NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1,
              ipa TEXT
            );
          ''');

          await db.execute('''
            CREATE TABLE answer_log (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              attempt_id TEXT NOT NULL UNIQUE,
              word_id TEXT NOT NULL,
              mode TEXT NOT NULL,
              level TEXT NOT NULL,
              result TEXT NOT NULL,
              hint_used INTEGER NOT NULL DEFAULT 0,
              duration_ms INTEGER NOT NULL,
              answered_at INTEGER NOT NULL,
              FOREIGN KEY (word_id) REFERENCES words (word) ON DELETE RESTRICT
            );
          ''');

          await db.execute('CREATE INDEX idx_answer_log_answered_at ON answer_log (answered_at);');
          await db.execute('CREATE INDEX idx_answer_log_word_id ON answer_log (word_id);');
          await db.execute('CREATE INDEX idx_words_level_active ON words (level, is_active);');
        },
      );

      // Seed words table
      await v2Db.insert('words', {
        'word': 'advantage',
        'level': 'medium',
        'pos': 'noun',
        'meaning_id': 'keuntungan',
        'definition_id': 'keadaan yang menguntungkan',
        'example_en': 'It gives an advantage.',
        'example_id': 'Ini memberi keuntungan.',
        'fallback_distractors': '["advantaje", "advantege"]',
        'is_active': 1,
        'ipa': 'ædˈvæntɪdʒ',
      });

      await v2Db.insert('words', {
        'word': 'initiative',
        'level': 'medium',
        'pos': 'noun',
        'meaning_id': 'inisiatif',
        'definition_id': 'kemampuan bertindak sendiri',
        'example_en': 'Take the initiative.',
        'example_id': 'Ambil inisiatif.',
        'fallback_distractors': '["initiatif", "inisitative"]',
        'is_active': 1,
        'ipa': 'ɪˈnɪʃətɪv',
      });

      // Seed realistic user answer history across modes, levels, and results
      final historicalLogs = [
        {
          'attempt_id': 'att_001',
          'word_id': 'advantage',
          'mode': 'type',
          'level': 'medium',
          'result': 'correct',
          'hint_used': 0,
          'duration_ms': 3200,
          'answered_at': 1700000000000,
        },
        {
          'attempt_id': 'att_002',
          'word_id': 'advantage',
          'mode': 'type',
          'level': 'medium',
          'result': 'correct',
          'hint_used': 0,
          'duration_ms': 2900,
          'answered_at': 1700000010000,
        },
        {
          'attempt_id': 'att_003',
          'word_id': 'initiative',
          'mode': 'type',
          'level': 'medium',
          'result': 'wrong',
          'hint_used': 0,
          'duration_ms': 4500,
          'answered_at': 1700000020000,
        },
        {
          'attempt_id': 'att_004',
          'word_id': 'initiative',
          'mode': 'choice',
          'level': 'medium',
          'result': 'skipped',
          'hint_used': 1,
          'duration_ms': 1200,
          'answered_at': 1700000030000,
        },
      ];

      for (final log in historicalLogs) {
        await v2Db.insert('answer_log', log);
      }

      // Close v2 connection before triggering migration via AppDatabase
      await v2Db.close();

      // 2. Open via AppDatabase.withPath to trigger onUpgrade to v3
      currentAppDb = AppDatabase.withPath(testDbPath);
      final upgradedDb = await currentAppDb!.database;

      // 3. Verify database version is 3
      final version = await upgradedDb.getVersion();
      expect(version, equals(3), reason: 'Database version must be upgraded to 3');
      expect(AppConstants.databaseVersion, equals(3));
      expect(AppConstants.defaultContentVersion, equals(2), reason: 'Content version must remain untouched');

      // 4. Verify all answer_log indices are present
      final indexRows = await upgradedDb.rawQuery("PRAGMA index_list('answer_log');");
      final indexNames = indexRows.map((r) => r['name'] as String).toSet();

      expect(indexNames, contains('idx_answer_log_answered_at'));
      expect(indexNames, contains('idx_answer_log_word_id'));
      expect(indexNames, contains('idx_answer_log_stats_filter'));
      expect(indexNames, contains('idx_answer_log_word_mode_history'));

      // 5. Verify index columns for idx_answer_log_stats_filter (mode, level, result)
      final statsFilterInfo = await upgradedDb.rawQuery("PRAGMA index_info('idx_answer_log_stats_filter');");
      final statsFilterColumns = statsFilterInfo.map((r) => r['name'] as String).toList();
      expect(statsFilterColumns, equals(['mode', 'level', 'result']));

      // 6. Verify index columns for idx_answer_log_word_mode_history (mode, word_id, result, answered_at)
      final historyInfo = await upgradedDb.rawQuery("PRAGMA index_info('idx_answer_log_word_mode_history');");
      final historyColumns = historyInfo.map((r) => r['name'] as String).toList();
      expect(historyColumns, equals(['mode', 'word_id', 'result', 'answered_at']));

      // 7. Verify all historical data is completely preserved
      final preservedLogs = await upgradedDb.query('answer_log', orderBy: 'id ASC');
      expect(preservedLogs.length, equals(historicalLogs.length));
      for (var i = 0; i < historicalLogs.length; i++) {
        expect(preservedLogs[i]['attempt_id'], equals(historicalLogs[i]['attempt_id']));
        expect(preservedLogs[i]['word_id'], equals(historicalLogs[i]['word_id']));
        expect(preservedLogs[i]['mode'], equals(historicalLogs[i]['mode']));
        expect(preservedLogs[i]['level'], equals(historicalLogs[i]['level']));
        expect(preservedLogs[i]['result'], equals(historicalLogs[i]['result']));
        expect(preservedLogs[i]['hint_used'], equals(historicalLogs[i]['hint_used']));
        expect(preservedLogs[i]['duration_ms'], equals(historicalLogs[i]['duration_ms']));
        expect(preservedLogs[i]['answered_at'], equals(historicalLogs[i]['answered_at']));
      }

      final preservedWords = await upgradedDb.query('words', orderBy: 'word ASC');
      expect(preservedWords.length, equals(2));
      expect(preservedWords[0]['word'], equals('advantage'));
      expect(preservedWords[0]['ipa'], equals('ædˈvæntɪdʒ'));
      expect(preservedWords[1]['word'], equals('initiative'));
      expect(preservedWords[1]['ipa'], equals('ɪˈnɪʃətɪv'));

      // 8. Test Rollback capability without harming user history
      await AppDatabase.rollbackV3Indices(upgradedDb);

      final indexRowsAfterRollback = await upgradedDb.rawQuery("PRAGMA index_list('answer_log');");
      final indexNamesAfterRollback = indexRowsAfterRollback.map((r) => r['name'] as String).toSet();
      expect(indexNamesAfterRollback, isNot(contains('idx_answer_log_stats_filter')));
      expect(indexNamesAfterRollback, isNot(contains('idx_answer_log_word_mode_history')));

      // User data is still fully intact after index rollback
      final logsAfterRollback = await upgradedDb.query('answer_log');
      expect(logsAfterRollback.length, equals(historicalLogs.length));
    });

    test('Fresh database install (onCreate) creates v3 schema and all indices immediately', () async {
      currentAppDb = AppDatabase.withPath(testDbPath);
      final freshDb = await currentAppDb!.database;

      final version = await freshDb.getVersion();
      expect(version, equals(3));

      final indexRows = await freshDb.rawQuery("PRAGMA index_list('answer_log');");
      final indexNames = indexRows.map((r) => r['name'] as String).toSet();

      expect(indexNames, contains('idx_answer_log_answered_at'));
      expect(indexNames, contains('idx_answer_log_word_id'));
      expect(indexNames, contains('idx_answer_log_stats_filter'));
      expect(indexNames, contains('idx_answer_log_word_mode_history'));

      final wordsIndices = await freshDb.rawQuery("PRAGMA index_list('words');");
      final wordsIndexNames = wordsIndices.map((r) => r['name'] as String).toSet();
      expect(wordsIndexNames, contains('idx_words_level_active'));
    });
  });
}
