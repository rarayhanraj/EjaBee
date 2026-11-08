import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/data_licenses.dart';
import 'data/database/app_database.dart';
import 'data/datasources/content_update_manager.dart';
import 'data/repositories/word_repository.dart';
import 'presentation/providers/game_providers.dart';
import 'presentation/screens/splash_screen.dart';
import 'services/lifecycle_service.dart';
import 'services/tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Register third-party data licenses (ipa-dict & CMUdict)
  registerDataLicenses();

  // Disable runtime network font fetching for 100% offline compliance and fast startup
  GoogleFonts.config.allowRuntimeFetching = false;

  // Global Flutter error catching to prevent unhandled crashes
  FlutterError.onError = (details) {
    AppLogger.e('Flutter UI error caught: ${details.exceptionAsString()}', details.exception, details.stack, 'main');
  };

  // Enforce Portrait Only orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style (transparent status bar, dark icons)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Initialize SQLite database instance
  final dbProvider = AppDatabase.instance;
  try {
    await dbProvider.database;
  } catch (e, s) {
    AppLogger.e('Failed to pre-open database: $e', e, s, 'main');
  }

  // Initialize ContentUpdateManager and load initial vocabulary
  final wordRepo = SqliteWordRepository(dbProvider: dbProvider);
  final contentManager = ContentUpdateManager(wordRepository: wordRepo, prefs: prefs);
  try {
    await contentManager.initializeOrUpdateWords();
  } catch (e, s) {
    AppLogger.e('Content initialization error: $e', e, s, 'main');
  }

  // Initialize LifecycleService to halt audio on interruption
  final ttsService = TtsService();
  final lifecycleService = LifecycleService(ttsService: ttsService);
  lifecycleService.startListening();

  AppLogger.i('EjaBee initialized successfully in 100% Offline Mode', 'main');

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ttsServiceProvider.overrideWithValue(ttsService),
        lifecycleServiceProvider.overrideWithValue(lifecycleService),
      ],
      child: const EjaBeeApp(),
    ),
  );
}

class EjaBeeApp extends ConsumerWidget {
  const EjaBeeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeSettingProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}
