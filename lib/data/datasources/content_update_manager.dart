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

  ContentUpdateManager({
    required WordRepository wordRepository,
    required SharedPreferences prefs,
  })  : _wordRepository = wordRepository,
        _prefs = prefs;

  /// Check if words dataset needs to be initialized or upgraded
  Future<bool> initializeOrUpdateWords({bool force = false}) async {
    try {
      final currentVersion = _prefs.getInt(AppConstants.prefKeyContentVersion) ?? 0;
      final existingCount = await _wordRepository.getActiveWordCount();

      // Check if DB is empty or version changed
      if (existingCount > 0 && currentVersion >= AppConstants.defaultContentVersion && !force) {
        AppLogger.i('Content is up to date (version: $currentVersion, words: $existingCount)', 'ContentUpdateManager');
        return true;
      }

      AppLogger.i('Loading vocabulary from assets: ${AppConstants.wordsAssetPath}', 'ContentUpdateManager');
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
      AppLogger.i('Successfully synced ${words.length} vocabulary items in single transaction', 'ContentUpdateManager');
      return true;

    } catch (e, stack) {
      AppLogger.e('Error updating vocabulary content', e, stack, 'ContentUpdateManager');
      return false;
    }
  }
}
