import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_logger.dart';
import '../../data/database/app_database.dart';
import '../../data/datasources/content_update_manager.dart';
import '../../data/repositories/answer_log_repository.dart';
import '../../data/repositories/word_repository.dart';
import '../../domain/entities/game_session.dart';
import '../../services/audio_readiness_service.dart';
import '../../services/lifecycle_service.dart';
import '../../services/sound_effects_service.dart';
import '../../services/tts_service.dart';
import 'settings_provider.dart';

export 'settings_provider.dart';

// SharedPreferences Provider (must be overridden in main with await SharedPreferences.getInstance())
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

// App Database Provider
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});

// Repositories
final wordRepositoryProvider = Provider<WordRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SqliteWordRepository(dbProvider: db);
});

final answerLogRepositoryProvider = Provider<AnswerLogRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SqliteAnswerLogRepository(dbProvider: db);
});

// Services
final ttsServiceProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  ref.onDispose(() => tts.dispose());
  return tts;
});

final audioReadinessServiceProvider = Provider<AudioReadinessService>((ref) {
  return AudioReadinessService();
});

final soundEffectsServiceProvider = Provider<SoundEffectsService>((ref) {
  final sfx = SoundEffectsService();
  final sfxEnabled = ref.watch(sfxEnabledSettingProvider);
  final hapticEnabled = ref.watch(hapticEnabledSettingProvider);
  sfx.sfxEnabled = sfxEnabled;
  sfx.hapticEnabled = hapticEnabled;
  ref.onDispose(() => sfx.dispose());
  return sfx;
});

final lifecycleServiceProvider = Provider<LifecycleService>((ref) {
  final tts = ref.watch(ttsServiceProvider);
  final lifecycle = LifecycleService(ttsService: tts);
  lifecycle.startListening();
  ref.onDispose(() => lifecycle.stopListening());
  return lifecycle;
});

final audioReadinessStatusProvider = FutureProvider<AudioReadinessStatus>((ref) async {
  final service = ref.watch(audioReadinessServiceProvider);
  return await service.checkReadiness();
});

// Content Update Manager
final contentUpdateManagerProvider = Provider<ContentUpdateManager>((ref) {
  final wordRepo = ref.watch(wordRepositoryProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  return ContentUpdateManager(wordRepository: wordRepo, prefs: prefs);
});

// Overall Summary Stats Provider
final overallStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final logRepo = ref.watch(answerLogRepositoryProvider);
  return await logRepo.getOverallSummary();
});

// Current Game Mode & Level Selection
final selectedModeProvider = StateProvider<GameMode>((ref) => GameMode.type);
final selectedLevelProvider = StateProvider<GameLevel>((ref) => GameLevel.easy);

// SCOWL Dictionary Set Provider (cached asynchronously from assets)
final scowlDictionaryProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final raw = await rootBundle.loadString(AppConstants.scowlAssetPath);
    return raw
        .split('\n')
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.isNotEmpty)
        .toSet();
  } catch (e) {
    AppLogger.w('Failed to load SCOWL dictionary from assets: $e', 'game_providers');
    return <String>{};
  }
});

// Learning dataset words set provider
final learningDatasetProvider = FutureProvider<Set<String>>((ref) async {
  try {
    final wordRepo = ref.watch(wordRepositoryProvider);
    return await wordRepo.getAllWordStrings();
  } catch (e) {
    AppLogger.w('Failed to load learning dataset: $e', 'game_providers');
    return <String>{};
  }
});
