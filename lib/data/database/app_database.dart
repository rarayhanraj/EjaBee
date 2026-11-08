import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_logger.dart';

/// Database provider and SQLite schema manager for EjaBee
class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _sharedDatabase;
  Database? _customDatabase;
  final String? _customPath;

  AppDatabase._internal() : _customPath = null;

  @visibleForTesting
  AppDatabase.withPath(String path) : _customPath = path;

  Future<Database> get database async {
    if (_customPath != null) {
      if (_customDatabase != null) return _customDatabase!;
      _customDatabase = await _initDatabase();
      return _customDatabase!;
    }
    if (_sharedDatabase != null) return _sharedDatabase!;
    _sharedDatabase = await _initDatabase();
    return _sharedDatabase!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath;
    if (_customPath != null) {
      dbPath = _customPath!;
    } else {
      final docsDir = await getApplicationDocumentsDirectory();
      dbPath = p.join(docsDir.path, AppConstants.databaseName);
    }

    AppLogger.i('Initializing SQLite database at: $dbPath', 'AppDatabase');

    return await openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onConfigure: (db) async {
        // Enforce strict SQLite foreign key integrity on each connection
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onOpen: (db) async {
        // Ensure foreign keys remain enabled
        await db.execute('PRAGMA foreign_keys = ON;');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        AppLogger.i('Upgrading database schema from $oldVersion to $newVersion', 'AppDatabase');
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE words ADD COLUMN ipa TEXT;');
        }
        if (oldVersion < 3) {
          await db.execute('CREATE INDEX IF NOT EXISTS idx_answer_log_stats_filter ON answer_log (mode, level, result);');
          await db.execute('CREATE INDEX IF NOT EXISTS idx_answer_log_word_mode_history ON answer_log (mode, word_id, result, answered_at DESC);');
        }
      },
      onCreate: (db, version) async {
        AppLogger.i('Creating database schema version $version', 'AppDatabase');

        // Words Table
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

        // Answer Log Table
        await db.execute('''
          CREATE TABLE answer_log (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            attempt_id TEXT UNIQUE NOT NULL,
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

        // Create Indices
        await db.execute('CREATE INDEX idx_answer_log_answered_at ON answer_log (answered_at);');
        await db.execute('CREATE INDEX idx_answer_log_word_id ON answer_log (word_id);');
        await db.execute('CREATE INDEX idx_words_level_active ON words (level, is_active);');
        await db.execute('CREATE INDEX idx_answer_log_stats_filter ON answer_log (mode, level, result);');
        await db.execute('CREATE INDEX idx_answer_log_word_mode_history ON answer_log (mode, word_id, result, answered_at DESC);');
      },
    );
  }

  /// Rollback helper for database v3 statistics indices.
  /// Used for test verification and safe rollbacks if needed.
  @visibleForTesting
  static Future<void> rollbackV3Indices(Database db) async {
    await db.execute('DROP INDEX IF EXISTS idx_answer_log_stats_filter;');
    await db.execute('DROP INDEX IF EXISTS idx_answer_log_word_mode_history;');
  }

  Future<void> close() async {
    if (_customPath != null) {
      final db = _customDatabase;
      if (db != null) {
        await db.close();
        _customDatabase = null;
      }
    } else {
      final db = _sharedDatabase;
      if (db != null) {
        await db.close();
        _sharedDatabase = null;
      }
    }
  }
}
