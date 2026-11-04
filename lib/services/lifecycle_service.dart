import 'package:flutter/widgets.dart';
import '../../core/utils/app_logger.dart';
import 'tts_service.dart';

/// App Lifecycle observer to halt audio and pause gameplay on interruption,
/// and restore gameplay state / replay interrupted audio on return
/// Conforming to PRD §6.10
class LifecycleService with WidgetsBindingObserver {
  final TtsService _ttsService;
  final VoidCallback? onPauseGameplay;
  final VoidCallback? onResumeGameplay;

  VoidCallback? _activeGamePause;
  VoidCallback? _activeGameResume;
  bool Function()? _isWaitingForAnswer;

  LifecycleService({
    required TtsService ttsService,
    this.onPauseGameplay,
    this.onResumeGameplay,
  }) : _ttsService = ttsService;

  void startListening() {
    WidgetsBinding.instance.addObserver(this);
    AppLogger.d('Registered lifecycle observer', 'LifecycleService');
  }

  void stopListening() {
    WidgetsBinding.instance.removeObserver(this);
    AppLogger.d('Unregistered lifecycle observer', 'LifecycleService');
  }

  /// Register active game session callbacks (Stopwatch, Bar timer, audio replay)
  void registerGameSession({
    required VoidCallback onPause,
    required VoidCallback onResume,
    required bool Function() isWaitingForAnswer,
  }) {
    _activeGamePause = onPause;
    _activeGameResume = onResume;
    _isWaitingForAnswer = isWaitingForAnswer;
    AppLogger.d('Registered active game session lifecycle callbacks', 'LifecycleService');
  }

  /// Unregister callbacks when game screen is disposed
  void unregisterGameSession() {
    _activeGamePause = null;
    _activeGameResume = null;
    _isWaitingForAnswer = null;
    AppLogger.d('Unregistered active game session lifecycle callbacks', 'LifecycleService');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AppLogger.d('App lifecycle changed to: $state', 'LifecycleService');
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        // Silence TTS immediately when app loses focus or screen turns off
        _ttsService.stop(markAsInterrupted: true);

        // Pause global gameplay callback if set
        onPauseGameplay?.call();

        // Pause active game screen stopwatch and timer
        _activeGamePause?.call();
        break;

      case AppLifecycleState.resumed:
        // Resume global gameplay callback if set
        onResumeGameplay?.call();

        // Resume active game screen
        _activeGameResume?.call();

        // Replay audio 1x if it was interrupted while waiting for an answer
        final isWaiting = _isWaitingForAnswer?.call() ?? false;
        if (isWaiting && _ttsService.wasInterrupted) {
          AppLogger.i('App resumed while waiting for answer: replaying interrupted audio 1x', 'LifecycleService');
          _ttsService.replayIfInterrupted();
        }
        break;

      case AppLifecycleState.detached:
        _ttsService.stop();
        break;
    }
  }
}
