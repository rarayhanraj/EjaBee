import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../models/answer_log_model.dart';
import '../models/stats_models.dart';
import '../../core/utils/app_logger.dart';
import '../../domain/logic/statistics_calculator.dart';

abstract class AnswerLogRepository {
  Future<bool> logAnswer(AnswerLogModel log, {void Function(String message)? onDatabaseError});
  Future<List<Map<String, dynamic>>> getRecentLogs({int limit = 50, int offset = 0});
  Future<Map<String, dynamic>> getOverallSummary();
  Future<List<Map<String, dynamic>>> getSummaryByModeAndLevel();
  Future<List<Map<String, dynamic>>> getFrequentWrongWords({int limit = 10});
  Future<List<Map<String, dynamic>>> getDailyPerformanceTrend({int days = 7});
  Future<List<Map<String, dynamic>>> getWeeklyPerformanceTrend({int weeks = 4});
  Future<Map<String, int>> getMistakeCountsByWord();
  Future<void> clearAnswerLogs();

  // Redesign v3 Statistics API
  Future<AccuracySummary> getAccuracySummary({required String mode, String? level});
  Future<List<MasteredWordItem>> getMasteredWords({required String mode, String? level, int? limit});
  Future<List<FrequentMistakeItem>> getFrequentMistakeWords({
    required String mode,
    String? level,
    int? limit,
    Set<String>? excludedWords,
  });
  Future<List<FrequentMistakeItem>> getFrequentMistakesExcludingMastered({
    required String mode,
    String? level,
    int? limit,
  });
}

class SqliteAnswerLogRepository implements AnswerLogRepository {
  final AppDatabase _dbProvider;

  SqliteAnswerLogRepository({AppDatabase? dbProvider})
      : _dbProvider = dbProvider ?? AppDatabase.instance;

  @override
  Future<bool> logAnswer(
    AnswerLogModel log, {
    void Function(String message)? onDatabaseError,
  }) async {
    try {
      final db = await _dbProvider.database;
      // SQLite constraint UNIQUE on attempt_id. Using INSERT OR IGNORE for duplicate attempt prevention
      final id = await db.insert(
        'answer_log',
        log.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      if (id == 0) {
        // Ignored by SQLite UNIQUE constraint: duplicate attempt_id
        AppLogger.w('Duplicate attempt_id ignored (no-op): ${log.attemptId}', 'AnswerLogRepository');
        return true; // No-op, no additional record added, no further action needed
      }
      return true;
    } catch (e, stack) {
      AppLogger.e('Failed to log answer attempt: ${log.attemptId}', e, stack, 'AnswerLogRepository');
      // Non-duplicate database error: invoke callback so round can be unlocked
      if (onDatabaseError != null) {
        onDatabaseError('Gagal menyimpan hasil percobaan. Silakan coba kembali.');
      }
      return false;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentLogs({int limit = 50, int offset = 0}) async {
    final db = await _dbProvider.database;
    // Join answer_log with words table so inactive words still show their definition and details
    final results = await db.rawQuery('''
      SELECT 
        a.id,
        a.attempt_id,
        a.word_id,
        a.mode,
        a.level,
        a.result,
        a.hint_used,
        a.duration_ms,
        a.answered_at,
        w.pos,
        w.meaning_id,
        w.definition_id,
        w.example_en,
        w.example_id,
        w.is_active
      FROM answer_log a
      LEFT JOIN words w ON a.word_id = w.word
      ORDER BY a.answered_at DESC
      LIMIT ? OFFSET ?
    ''', [limit, offset]);

    return results;
  }

  @override
  Future<Map<String, dynamic>> getOverallSummary() async {
    final db = await _dbProvider.database;
    final row = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_attempts,
        SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
        SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
        SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
      FROM answer_log
    ''');

    if (row.isEmpty) {
      return {
        'total': 0,
        'total_answered': 0,
        'correct': 0,
        'wrong': 0,
        'skipped': 0,
        'accuracy': null, // null displays as '—'
      };
    }

    final data = row.first;
    final correct = (data['correct'] as int?) ?? 0;
    final wrong = (data['wrong'] as int?) ?? 0;
    final skipped = (data['skipped'] as int?) ?? 0;
    final answered = correct + wrong;
    final double? accuracy = StatisticsCalculator.calculateAccuracy(correct: correct, wrong: wrong, skipped: skipped);

    return {
      'total': answered,
      'total_answered': answered,
      'correct': correct,
      'wrong': wrong,
      'skipped': skipped,
      'accuracy': accuracy,
    };
  }

  @override
  Future<List<Map<String, dynamic>>> getSummaryByModeAndLevel() async {
    final db = await _dbProvider.database;
    final results = await db.rawQuery('''
      SELECT 
        mode,
        level,
        COUNT(*) as total_attempts,
        SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
        SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
        SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
      FROM answer_log
      GROUP BY mode, level
      ORDER BY mode ASC, level ASC
    ''');

    return results.map((row) {
      final correct = (row['correct'] as int?) ?? 0;
      final wrong = (row['wrong'] as int?) ?? 0;
      final answered = correct + wrong;
      final double? accuracy = StatisticsCalculator.calculateAccuracy(correct: correct, wrong: wrong, skipped: (row['skipped'] as int?) ?? 0);

      return {
        'mode': row['mode'],
        'level': row['level'],
        'answered': answered,
        'correct': correct,
        'wrong': wrong,
        'skipped': row['skipped'] ?? 0,
        'accuracy': accuracy,
      };
    }).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getFrequentWrongWords({int limit = 10}) async {
    final db = await _dbProvider.database;
    // PRD §6.8:
    // 10 kata aktif (w.is_active = 1) dengan jumlah salah terbanyak
    // Syarat: minimal 2 percobaan non-skipped (correct + wrong >= 2)
    // Menampilkan jumlah salah dan total percobaan
    return await db.rawQuery('''
      SELECT 
        w.word,
        w.level,
        w.pos,
        w.meaning_id,
        w.definition_id,
        w.example_en,
        w.example_id,
        w.is_active,
        SUM(CASE WHEN a.result = 'wrong' THEN 1 ELSE 0 END) as wrong_count,
        SUM(CASE WHEN a.result IN ('correct', 'wrong') THEN 1 ELSE 0 END) as total_attempts
      FROM answer_log a
      JOIN words w ON a.word_id = w.word
      WHERE w.is_active = 1
      GROUP BY w.word
      HAVING total_attempts >= 2 AND wrong_count > 0
      ORDER BY wrong_count DESC, total_attempts DESC, w.word ASC
      LIMIT ?
    ''', [limit]);
  }

  @override
  Future<List<Map<String, dynamic>>> getDailyPerformanceTrend({int days = 7}) async {
    final db = await _dbProvider.database;
    final now = DateTime.now();
    final cutoffEpoch = now.subtract(Duration(days: days)).millisecondsSinceEpoch;

    final results = await db.rawQuery('''
      SELECT 
        date(answered_at / 1000, 'unixepoch', 'localtime') as day,
        SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
        SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
        SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
      FROM answer_log
      WHERE answered_at >= ?
      GROUP BY day
      ORDER BY day ASC
    ''', [cutoffEpoch]);

    final Map<String, Map<String, dynamic>> resultMap = {};
    for (final r in results) {
      final d = r['day'] as String?;
      if (d != null) {
        resultMap[d] = r;
      }
    }

    // Ensure all days within window are represented (days with no data show 0)
    final List<Map<String, dynamic>> continuousTrend = [];
    final dateFormat = DateFormat('yyyy-MM-dd');
    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = dateFormat.format(date);
      if (resultMap.containsKey(dateKey)) {
        continuousTrend.add({
          'day': dateKey,
          'correct': resultMap[dateKey]!['correct'] ?? 0,
          'wrong': resultMap[dateKey]!['wrong'] ?? 0,
          'skipped': resultMap[dateKey]!['skipped'] ?? 0,
        });
      } else {
        continuousTrend.add({
          'day': dateKey,
          'correct': 0,
          'wrong': 0,
          'skipped': 0,
        });
      }
    }

    return continuousTrend;
  }

  @override
  Future<List<Map<String, dynamic>>> getWeeklyPerformanceTrend({int weeks = 4}) async {
    final db = await _dbProvider.database;
    final now = DateTime.now();
    final cutoffEpoch = now.subtract(Duration(days: weeks * 7)).millisecondsSinceEpoch;

    final results = await db.rawQuery('''
      SELECT 
        strftime('%Y-W%W', answered_at / 1000, 'unixepoch', 'localtime') as week,
        SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
        SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
        SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
      FROM answer_log
      WHERE answered_at >= ?
      GROUP BY week
      ORDER BY week ASC
    ''', [cutoffEpoch]);

    return results;
  }

  @override
  Future<Map<String, int>> getMistakeCountsByWord() async {
    try {
      final db = await _dbProvider.database;
      final rows = await db.rawQuery('''
        SELECT word_id, COUNT(*) as mistake_count
        FROM answer_log
        WHERE result = 'wrong'
        GROUP BY word_id
      ''');
      final Map<String, int> result = {};
      for (final r in rows) {
        final w = r['word_id'] as String?;
        final count = r['mistake_count'] as int? ?? 0;
        if (w != null && count > 0) {
          result[w.toLowerCase().trim()] = count;
        }
      }
      return result;
    } catch (e) {
      AppLogger.w('Failed to get mistake counts: $e', 'AnswerLogRepository');
      return {};
    }
  }

  @override
  Future<void> clearAnswerLogs() async {
    final db = await _dbProvider.database;
    await db.delete('answer_log');
    AppLogger.i('Cleared all answer_log records (data reset)', 'AnswerLogRepository');
  }

  // ---------------------------------------------------------------------------
  // Redesign v3 Statistics Queries & Dart Aggregations
  // ---------------------------------------------------------------------------

  @override
  Future<AccuracySummary> getAccuracySummary({required String mode, String? level}) async {
    final db = await _dbProvider.database;
    final isLevelFiltered = level != null && level != 'all';
    final String query = '''
      SELECT 
        SUM(CASE WHEN result = 'correct' THEN 1 ELSE 0 END) as correct,
        SUM(CASE WHEN result = 'wrong' THEN 1 ELSE 0 END) as wrong,
        SUM(CASE WHEN result = 'skipped' THEN 1 ELSE 0 END) as skipped
      FROM answer_log
      WHERE mode = ? ${isLevelFiltered ? 'AND level = ?' : ''}
    ''';
    final List<dynamic> args = isLevelFiltered ? [mode, level] : [mode];
    final rows = await db.rawQuery(query, args);

    if (rows.isEmpty) {
      return AccuracySummary.empty();
    }

    final data = rows.first;
    final correct = (data['correct'] as int?) ?? 0;
    final wrong = (data['wrong'] as int?) ?? 0;
    final skipped = (data['skipped'] as int?) ?? 0;
    final answered = correct + wrong;
    final double? accuracy = StatisticsCalculator.calculateAccuracy(
      correct: correct,
      wrong: wrong,
      skipped: skipped,
    );

    return AccuracySummary(
      correct: correct,
      wrong: wrong,
      skipped: skipped,
      answered: answered,
      accuracyPercentage: accuracy,
    );
  }

  @override
  Future<List<MasteredWordItem>> getMasteredWords({
    required String mode,
    String? level,
    int? limit,
  }) async {
    final db = await _dbProvider.database;
    final isLevelFiltered = level != null && level != 'all';
    final String query = '''
      SELECT 
        a.word_id,
        a.result,
        a.answered_at,
        w.level,
        w.meaning_id
      FROM answer_log a
      JOIN words w ON a.word_id = w.word
      WHERE a.mode = ? AND w.is_active = 1
        ${isLevelFiltered ? 'AND w.level = ?' : ''}
      ORDER BY a.word_id ASC, a.answered_at DESC
    ''';
    final List<dynamic> args = isLevelFiltered ? [mode, level] : [mode];
    final rows = await db.rawQuery(query, args);

    // Group attempts by word
    final Map<String, List<Map<String, dynamic>>> attemptsByWord = {};
    for (final row in rows) {
      final word = row['word_id'] as String;
      (attemptsByWord[word] ??= []).add(row);
    }

    final List<MasteredWordItem> masteredList = [];
    for (final entry in attemptsByWord.entries) {
      final wordAttempts = entry.value;
      // Skipped attempts are neutral and skipped per requirements
      final nonSkipped = wordAttempts.where((att) => att['result'] != 'skipped').toList();

      // Condition: minimum 3 non-skipped attempts, and the latest 3 must all be 'correct'
      if (nonSkipped.length >= 3) {
        final latestThree = nonSkipped.take(3).toList();
        final allCorrect = latestThree.every((att) => att['result'] == 'correct');
        if (allCorrect) {
          final firstRow = nonSkipped.first;
          masteredList.add(MasteredWordItem(
            word: entry.key,
            level: firstRow['level'] as String,
            meaningId: firstRow['meaning_id'] as String,
            lastAnsweredAt: firstRow['answered_at'] as int,
          ));
        }
      }
    }

    // Sort: most recently mastered first, tie-breaker alphabetical
    masteredList.sort((a, b) {
      final cmp = b.lastAnsweredAt.compareTo(a.lastAnsweredAt);
      if (cmp != 0) return cmp;
      return a.word.compareTo(b.word);
    });

    if (limit != null && limit > 0) {
      return masteredList.take(limit).toList();
    }
    return masteredList;
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakeWords({
    required String mode,
    String? level,
    int? limit,
    Set<String>? excludedWords,
  }) async {
    final db = await _dbProvider.database;
    final isLevelFiltered = level != null && level != 'all';
    final String query = '''
      SELECT 
        w.word,
        w.level,
        w.meaning_id,
        SUM(CASE WHEN a.result = 'wrong' THEN 1 ELSE 0 END) as wrong_count,
        SUM(CASE WHEN a.result IN ('correct', 'wrong') THEN 1 ELSE 0 END) as total_attempts
      FROM answer_log a
      JOIN words w ON a.word_id = w.word
      WHERE a.mode = ? AND w.is_active = 1
        ${isLevelFiltered ? 'AND w.level = ?' : ''}
      GROUP BY w.word
      HAVING total_attempts >= 2 AND wrong_count > 0
      ORDER BY wrong_count DESC, total_attempts DESC, w.word ASC
    ''';
    final List<dynamic> args = isLevelFiltered ? [mode, level] : [mode];
    final rows = await db.rawQuery(query, args);

    Iterable<FrequentMistakeItem> items = rows.map((r) => FrequentMistakeItem(
      word: r['word'] as String,
      level: r['level'] as String,
      meaningId: r['meaning_id'] as String,
      wrongCount: (r['wrong_count'] as int?) ?? 0,
      totalAttempts: (r['total_attempts'] as int?) ?? 0,
    ));

    // Exclude words in Dart (e.g. Mastered words) to avoid SQLite variable limit on old Android
    if (excludedWords != null && excludedWords.isNotEmpty) {
      items = items.where((item) => !excludedWords.contains(item.word));
    }

    final list = items.toList();
    // Top-N limit applied in Dart AFTER exclusion so Top 3 remains full
    if (limit != null && limit > 0) {
      return list.take(limit).toList();
    }
    return list;
  }

  @override
  Future<List<FrequentMistakeItem>> getFrequentMistakesExcludingMastered({
    required String mode,
    String? level,
    int? limit,
  }) async {
    // 1. Get all mastered words for this mode across all levels to guarantee complete exclusion
    final allMastered = await getMasteredWords(mode: mode, level: null);
    final masteredSet = allMastered.map((m) => m.word).toSet();

    // 2. Fetch frequent mistakes and filter in Dart
    return await getFrequentMistakeWords(
      mode: mode,
      level: level,
      limit: limit,
      excludedWords: masteredSet,
    );
  }
}
