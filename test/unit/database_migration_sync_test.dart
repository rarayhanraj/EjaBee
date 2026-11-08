import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ejabee/core/constants/app_constants.dart';
import 'package:ejabee/data/database/app_database.dart';
import 'package:ejabee/data/models/word_model.dart';
import 'package:ejabee/data/repositories/word_repository.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('SQLite Migration & Sync Tests (Tahap 2)', () {
    late Directory tempDir;
    late String testDbPath;
    AppDatabase? currentAppDb;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('ejabee_test_db_');
      testDbPath = p.join(tempDir.path, 'test_ejabee.db');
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

    test('Migrates from v1 to v2 and updates words without breaking FOREIGN KEY RESTRICT', () async {
      // 1. Setup a v1 database directly with the legacy schema (no ipa column)
      final v1Db = await openDatabase(
        testDbPath,
        version: 1,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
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
              is_active INTEGER NOT NULL DEFAULT 1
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
        },
      );

      // Seed initial v1 words
      await v1Db.insert('words', {
        'word': 'apple',
        'level': 'easy',
        'pos': 'noun',
        'meaning_id': 'apel',
        'definition_id': 'buah apel',
        'example_en': 'I eat an apple.',
        'example_id': 'Saya makan apel.',
        'fallback_distractors': '["aple", "appel"]',
        'is_active': 1,
      });

      await v1Db.insert('words', {
        'word': 'banana',
        'level': 'easy',
        'pos': 'noun',
        'meaning_id': 'pisang',
        'definition_id': 'buah pisang',
        'example_en': 'Monkeys like banana.',
        'example_id': 'Monyet suka pisang.',
        'fallback_distractors': '["banna", "banan"]',
        'is_active': 1,
      });

      // Insert answer_log referencing 'apple' (enforcing ON DELETE RESTRICT)
      await v1Db.insert('answer_log', {
        'attempt_id': 'attempt-uuid-001',
        'word_id': 'apple',
        'mode': 'type',
        'level': 'easy',
        'result': 'correct',
        'hint_used': 0,
        'duration_ms': 2500,
        'answered_at': 1730000000000,
      });

      await v1Db.close();

      // 2. Open via AppDatabase.withPath to trigger onUpgrade to v2
      final appDb = AppDatabase.withPath(testDbPath);
      currentAppDb = appDb;
      final upgradedDb = await appDb.database;

      // Verify that database version is upgraded to AppConstants.databaseVersion (2)
      final versionResult = await upgradedDb.getVersion();
      expect(versionResult, equals(AppConstants.databaseVersion));

      // Verify that 'ipa' column exists in table info
      final tableInfo = await upgradedDb.rawQuery('PRAGMA table_info(words);');
      final columnNames = tableInfo.map((row) => row['name'] as String).toList();
      expect(columnNames, contains('ipa'));

      // 3. Test syncWordsSingleTransaction with new IPA data
      final repo = SqliteWordRepository(dbProvider: appDb);

      final newWordList = [
        const WordModel(
          word: 'apple',
          level: 'easy',
          pos: 'noun',
          meaningId: 'apel',
          definitionId: 'buah apel yang manis dan segar',
          exampleEn: 'I eat a red apple.',
          exampleId: 'Saya makan apel merah.',
          fallbackDistractors: ['aple', 'appel'],
          ipa: 'ˈæpəl',
        ),
        const WordModel(
          word: 'cherry',
          level: 'easy',
          pos: 'noun',
          meaningId: 'ceri',
          definitionId: 'buah ceri merah kecil',
          exampleEn: 'A sweet cherry.',
          exampleId: 'Buah ceri manis.',
          fallbackDistractors: ['chery', 'cherri'],
          ipa: 'ˈtʃɛri',
        ),
      ];

      // This would FAIL with FOREIGN KEY constraint failed under old ConflictAlgorithm.replace
      // But MUST SUCCEED with UPDATE-then-INSERT
      await repo.syncWordsSingleTransaction(newWordList);

      // 4. Verify answer_log is completely preserved
      final logs = await upgradedDb.query('answer_log');
      expect(logs.length, equals(1));
      expect(logs.first['word_id'], equals('apple'));
      expect(logs.first['attempt_id'], equals('attempt-uuid-001'));

      // 5. Verify updated words and new columns
      final apple = await repo.getWordByWordId('apple');
      expect(apple, isNotNull);
      expect(apple!.ipa, equals('ˈæpəl'));
      expect(apple.meaningId, equals('apel'));
      expect(apple.definitionId, equals('buah apel yang manis dan segar'));
      expect(apple.isActive, isTrue);

      final cherry = await repo.getWordByWordId('cherry');
      expect(cherry, isNotNull);
      expect(cherry!.ipa, equals('ˈtʃɛri'));
      expect(cherry.isActive, isTrue);

      // 6. Verify that unmentioned word ('banana') is soft-deactivated, not deleted
      final banana = await repo.getWordByWordId('banana');
      expect(banana, isNotNull);
      expect(banana!.isActive, isFalse);

      await appDb.close();
    });

    test('upsertWords preserves foreign keys and updates IPA', () async {
      final appDb = AppDatabase.withPath(testDbPath);
      currentAppDb = appDb;
      final repo = SqliteWordRepository(dbProvider: appDb);

      // Create initial words in v2
      await repo.upsertWords([
        const WordModel(
          word: 'dragon',
          level: 'medium',
          pos: 'noun',
          meaningId: 'naga',
          definitionId: 'makhluk mitos bertubuh besar',
          exampleEn: 'The dragon breathes fire.',
          exampleId: 'Naga itu menyemburkan api.',
          fallbackDistractors: ['draggon', 'dragn'],
          ipa: 'ˈdræɡən',
        ),
      ]);

      final db = await appDb.database;
      await db.insert('answer_log', {
        'attempt_id': 'attempt-uuid-dragon-1',
        'word_id': 'dragon',
        'mode': 'choice',
        'level': 'medium',
        'result': 'correct',
        'hint_used': 0,
        'duration_ms': 1800,
        'answered_at': 1730000005000,
      });

      // Update dragon with updated IPA or definition
      await repo.upsertWords([
        const WordModel(
          word: 'dragon',
          level: 'medium',
          pos: 'noun',
          meaningId: 'naga perkasa',
          definitionId: 'makhluk mitos bertubuh besar bersayap',
          exampleEn: 'The dragon flies high.',
          exampleId: 'Naga itu terbang tinggi.',
          fallbackDistractors: ['draggon', 'dragn'],
          ipa: 'ˈdræɡən',
        ),
      ]);

      final updatedDragon = await repo.getWordByWordId('dragon');
      expect(updatedDragon!.meaningId, equals('naga perkasa'));
      expect(updatedDragon.ipa, equals('ˈdræɡən'));

      // Check log remains intact
      final logs = await db.query('answer_log', where: 'word_id = ?', whereArgs: ['dragon']);
      expect(logs.length, equals(1));
      expect(logs.first['attempt_id'], equals('attempt-uuid-dragon-1'));

      await appDb.close();
    });

    test('WordModel serialization handles null and non-null ipa accurately', () {
      const wordWithIpa = WordModel(
        word: 'acoustic',
        level: 'hard',
        pos: 'adjective',
        meaningId: 'akustik',
        definitionId: 'berkaitan dengan pendengaran atau bunyi',
        exampleEn: 'Acoustic guitar.',
        exampleId: 'Gitar akustik.',
        fallbackDistractors: ['akustic', 'acoustik'],
        ipa: 'əˈkustɪk',
      );

      final mapWithIpa = wordWithIpa.toMap();
      expect(mapWithIpa['ipa'], equals('əˈkustɪk'));
      final fromMapWithIpa = WordModel.fromMap(mapWithIpa);
      expect(fromMapWithIpa.ipa, equals('əˈkustɪk'));

      const wordWithoutIpa = WordModel(
        word: 'hedonist',
        level: 'hard',
        pos: 'noun',
        meaningId: 'hedonis',
        definitionId: 'orang yang mengejar kenikmatan semata',
        exampleEn: 'He is a known hedonist.',
        exampleId: 'Dia dikenal sebagai seorang hedonis.',
        fallbackDistractors: ['hedonis', 'hedonyst'],
        ipa: null,
      );

      final mapWithoutIpa = wordWithoutIpa.toMap();
      expect(mapWithoutIpa['ipa'], isNull);
      final fromMapWithoutIpa = WordModel.fromMap(mapWithoutIpa);
      expect(fromMapWithoutIpa.ipa, isNull);

      final copied = wordWithoutIpa.copyWith(ipa: 'ˈhidənɪst');
      expect(copied.ipa, equals('ˈhidənɪst'));
      expect(copied.word, equals('hedonist'));
    });

    test('Normalizes uppercase and whitespace in WordModel and repository sync', () async {
      // 1. fromJson with uppercase and edge whitespace
      final rawJson = {
        'word': '  ELEPHANT  ',
        'level': ' EASY ',
        'pos': '  noun ',
        'meaning_id': ' gajah ',
        'definition_id': ' hewan darat besar ',
        'example_en': ' An elephant has a trunk. ',
        'example_id': ' Gajah memiliki belalai. ',
        'fallback_distractors': ['elefant', 'elphant'],
        'ipa': 'ˈɛləfənt',
      };
      final fromJsonWord = WordModel.fromJson(rawJson);
      expect(fromJsonWord.word, equals('elephant'));
      expect(fromJsonWord.level, equals('easy'));

      // 2. toMap outputs lowercased and trimmed
      final mapped = fromJsonWord.toMap();
      expect(mapped['word'], equals('elephant'));
      expect(mapped['level'], equals('easy'));

      // 3. fromMap with edge whitespace and uppercase
      final rawMap = {
        'word': '  GIRAFFE  ',
        'level': ' MEDIUM ',
        'pos': 'noun',
        'meaning_id': 'jerapah',
        'definition_id': 'hewan berleher panjang',
        'example_en': 'Tall giraffe.',
        'example_id': 'Jerapah tinggi.',
        'fallback_distractors': '["giraff", "giraf"]',
        'is_active': 1,
        'ipa': 'dʒəˈræf',
      };
      final fromMapWord = WordModel.fromMap(rawMap);
      expect(fromMapWord.word, equals('giraffe'));
      expect(fromMapWord.level, equals('medium'));

      // 4. copyWith with uppercase and whitespace
      final updatedWithUpper = fromJsonWord.copyWith(word: '  MAMMOTH  ', level: ' HARD ');
      expect(updatedWithUpper.word, equals('mammoth'));
      expect(updatedWithUpper.level, equals('hard'));

      // 5. Test syncWordsSingleTransaction with un-normalized WordModel objects in SQLite
      final appDb = AppDatabase.withPath(testDbPath);
      currentAppDb = appDb;
      final repo = SqliteWordRepository(dbProvider: appDb);

      const unnormalizedWord = WordModel(
        word: '  CHAMELEON  ',
        level: '  HARD  ',
        pos: 'noun',
        meaningId: 'bunglon',
        definitionId: 'hewan reptil yang dapat berubah warna',
        exampleEn: 'The chameleon changes color.',
        exampleId: 'Bunglon berubah warna.',
        fallbackDistractors: ['chamelion', 'cameleon'],
        ipa: 'kəˈmiliən',
      );

      await repo.syncWordsSingleTransaction([unnormalizedWord]);

      // Query with mixed case and edge whitespace should succeed and return normalized word
      final fetched = await repo.getWordByWordId('  Chameleon  ');
      expect(fetched, isNotNull);
      expect(fetched!.word, equals('chameleon'));
      expect(fetched.level, equals('hard'));
      expect(fetched.ipa, equals('kəˈmiliən'));

      // Verify directly in raw SQLite query
      final db = await appDb.database;
      final rawRows = await db.query('words', where: 'word = ?', whereArgs: ['chameleon']);
      expect(rawRows.length, equals(1));
      expect(rawRows.first['word'], equals('chameleon'));

      await appDb.close();
    });

    test('Every multi-syllabic word in words.json contains exactly one primary stress marker (ˈ)', () {
      final jsonFile = File('assets/words.json');
      expect(jsonFile.existsSync(), isTrue);

      final jsonList = jsonDecode(jsonFile.readAsStringSync()) as List<dynamic>;
      final vowelRegex = RegExp(r'[aeiouæɑɔəɛɪʊʌɝɚ]+');
      final invalidWords = <String>[];

      for (final item in jsonList) {
        final map = item as Map<String, dynamic>;
        final word = map['word'] as String;
        final ipa = map['ipa'] as String?;
        if (ipa == null || ipa.trim().isEmpty) continue;

        final syllables = vowelRegex.allMatches(ipa).length;
        final primaryStressCount = 'ˈ'.allMatches(ipa).length;

        if (syllables > 1 && primaryStressCount != 1) {
          invalidWords.add('$word: /$ipa/ (syllables: $syllables, primary stresses: $primaryStressCount)');
        }
      }

      expect(
        invalidWords,
        isEmpty,
        reason: 'Found multi-syllabic words violating primary stress invariant: $invalidWords',
      );
    });
  });
}
