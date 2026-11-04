import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/word_model.dart';
import '../../core/utils/app_logger.dart';

abstract class WordRepository {
  Future<List<WordModel>> getActiveWordsByLevel(String level);
  Future<WordModel?> getWordByWordId(String wordId);
  Future<int> getActiveWordCount({String? level});
  Future<int> getTotalWordCount();
  Future<void> syncWordsSingleTransaction(List<WordModel> words);
  Future<void> upsertWords(List<WordModel> words);
  Future<void> softDeactivateWordsExcept(Set<String> activeWordIds);
  Future<Set<String>> getAllWordStrings();
}


class SqliteWordRepository implements WordRepository {
  final AppDatabase _dbProvider;

  SqliteWordRepository({AppDatabase? dbProvider})
      : _dbProvider = dbProvider ?? AppDatabase.instance;

  @override
  Future<List<WordModel>> getActiveWordsByLevel(String level) async {
    final db = await _dbProvider.database;
    final results = await db.query(
      'words',
      where: 'level = ? AND is_active = 1',
      whereArgs: [level.toLowerCase()],
      orderBy: 'word ASC',
    );
    return results.map((row) => WordModel.fromMap(row)).toList();
  }

  @override
  Future<WordModel?> getWordByWordId(String wordId) async {
    final db = await _dbProvider.database;
    final results = await db.query(
      'words',
      where: 'word = ?',
      whereArgs: [wordId.toLowerCase().trim()],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return WordModel.fromMap(results.first);
  }

  @override
  Future<int> getActiveWordCount({String? level}) async {
    final db = await _dbProvider.database;
    final String whereClause;
    final List<dynamic> whereArgs;
    if (level != null && level.isNotEmpty) {
      whereClause = 'level = ? AND is_active = 1';
      whereArgs = [level.toLowerCase()];
    } else {
      whereClause = 'is_active = 1';
      whereArgs = [];
    }
    final count = Sqflite.firstIntValue(await db.rawQuery(
      'SELECT COUNT(*) FROM words WHERE $whereClause',
      whereArgs,
    ));
    return count ?? 0;
  }

  @override
  Future<int> getTotalWordCount() async {
    final db = await _dbProvider.database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM words'));
    return count ?? 0;
  }

  @override
  Future<void> syncWordsSingleTransaction(List<WordModel> words) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      // 1. Soft-deactivate all existing words (preserves foreign keys in answer_log)
      await txn.update('words', {'is_active': 0});

      // 2. Upsert each word from the new dataset with is_active = 1
      final batch = txn.batch();
      for (final word in words) {
        final map = word.toMap();
        map['is_active'] = 1;
        batch.insert(
          'words',
          map,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
    AppLogger.i(
      'Single-transaction synced ${words.length} words (soft-deactivated old, upserted active)',
      'SqliteWordRepository',
    );
  }

  @override
  Future<void> upsertWords(List<WordModel> words) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final word in words) {
        batch.insert(
          'words',
          word.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
    AppLogger.i('Upserted ${words.length} words into SQLite', 'SqliteWordRepository');
  }

  @override
  Future<void> softDeactivateWordsExcept(Set<String> activeWordIds) async {
    final db = await _dbProvider.database;
    await db.transaction((txn) async {
      // Deactivate all words not in the active word set
      // Preserves existing rows to maintain answer_log foreign key integrity!
      final allWords = await txn.query('words', columns: ['word']);
      final batch = txn.batch();
      for (final row in allWords) {
        final w = row['word'] as String;
        if (!activeWordIds.contains(w)) {
          batch.update(
            'words',
            {'is_active': 0},
            where: 'word = ?',
            whereArgs: [w],
          );
        }
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<Set<String>> getAllWordStrings() async {
    final db = await _dbProvider.database;
    final results = await db.query('words', columns: ['word']);
    return results
        .map((row) => (row['word'] as String).toLowerCase().trim())
        .toSet();
  }
}
