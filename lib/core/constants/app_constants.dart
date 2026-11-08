/// System & Game Constants for EjaBee
class AppConstants {
  AppConstants._();

  // App Identity
  static const String appName = 'EjaBee';
  static const String appIdentifier = 'com.ejabee.app';
  static const String appVersion = '3.1.2';

  // Audio / TTS Engine Defaults
  static const String ttsDefaultEngine = 'com.google.android.tts';
  static const String ttsDefaultLocale = 'en-US';
  static const double ttsDefaultSpeechRate = 0.5;
  static const double ttsMinSpeechRate = 0.25;
  static const double ttsMaxSpeechRate = 1.0;
  static const double ttsDefaultPitch = 1.0;
  static const double ttsDefaultVolume = 1.0;
  static const String ttsAudioFailureMessage = 'Audio gagal, coba lagi';

  // Session & Gameplay
  static const int defaultSessionWindowSize = 10;
  static const int minWordLength = 3;
  static const int defaultFeedbackTimerSeconds = 5;
  static const int feedbackTimerHoldThresholdMs = 250;
  static const int screenTransitionDurationMs = 150;

  // Distractor Generator Rules
  static const int maxDistractorSearchIterations = 20;
  static const int requiredDistractorCount = 3;

  // Storage & Database
  static const String databaseName = 'ejabee.db';
  static const int databaseVersion = 2;
  static const int defaultContentVersion = 2;
  static const String prefKeyContentVersion = 'content_version';
  static const String prefKeySpeechRate = 'speech_rate';
  static const String prefKeyAutoAdvanceSeconds = 'auto_advance_seconds';
  static const String prefKeyDarkMode = 'dark_mode';
  static const String prefKeyLastSelectedMode = 'last_selected_mode';
  static const String prefKeyLastSelectedLevel = 'last_selected_level';

  // Assets Paths
  static const String wordsAssetPath = 'assets/words.json';
  static const String scowlAssetPath = 'assets/wordlist_scowl.txt';
}
