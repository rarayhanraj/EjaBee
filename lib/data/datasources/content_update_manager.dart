import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_logger.dart';
import '../models/word_model.dart';
import '../repositories/word_repository.dart';

/// Manages vocabulary asset loading and single-transaction database upsert & soft deactivation
class ContentUpdateManager {
  final WordRepository _wordRepository;
  final SharedPreferences _prefs;
  String? _lastSyncError;

  ContentUpdateManager({
    required WordRepository wordRepository,
    required SharedPreferences prefs,
  })  : _wordRepository = wordRepository,
        _prefs = prefs;

  String? get lastSyncError => _lastSyncError;
  bool get hasSyncError => _lastSyncError != null;

  /// Check if words dataset needs to be initialized or upgraded with automatic retry
  Future<bool> initializeOrUpdateWords({bool force = false, int maxRetries = 2}) async {
    _lastSyncError = null;
    int attempt = 0;

    while (attempt <= maxRetries) {
      attempt++;
      try {
        final currentVersion = _prefs.getInt(AppConstants.prefKeyContentVersion) ?? 0;
        final existingCount = await _wordRepository.getActiveWordCount();

        // Check if DB is empty or version changed
        if (existingCount > 0 && currentVersion >= AppConstants.defaultContentVersion && !force) {
          AppLogger.i('Content is up to date (version: $currentVersion, words: $existingCount)', 'ContentUpdateManager');
          return true;
        }

        AppLogger.i(
          'Loading vocabulary from assets (attempt $attempt/${maxRetries + 1}): ${AppConstants.wordsAssetPath}',
          'ContentUpdateManager',
        );
        final jsonString = await rootBundle.loadString(AppConstants.wordsAssetPath);
        final List<dynamic> jsonList = jsonDecode(jsonString);

        if (jsonList.isEmpty) {
          AppLogger.w('words.json is empty; skipping content upsert', 'ContentUpdateManager');
          return true;
        }

        final words = jsonList.map((item) => WordModel.fromJson(item as Map<String, dynamic>)).toList();

        // Single transaction upsert & soft deactivation (atomic, rollback on error)
        await _wordRepository.syncWordsSingleTransaction(words);

        // Save new content_version ONLY after successful transaction commit
        await _prefs.setInt(AppConstants.prefKeyContentVersion, AppConstants.defaultContentVersion);
        _lastSyncError = null;
        AppLogger.i('Successfully synced ${words.length} vocabulary items in single transaction', 'ContentUpdateManager');
        return true;

      } catch (e, stack) {
        _lastSyncError = e.toString();
        AppLogger.e('Error updating vocabulary content (attempt $attempt/${maxRetries + 1})', e, stack, 'ContentUpdateManager');
        if (attempt <= maxRetries) {
          await Future.delayed(const Duration(milliseconds: 250));
        }
      }
    }

    AppLogger.e('Vocabulary sync failed after ${maxRetries + 1} attempts: $_lastSyncError', null, null, 'ContentUpdateManager');
    return false;
  }
}
