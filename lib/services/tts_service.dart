import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_logger.dart';

/// Status of the audio playback in the current round
enum AudioPlaybackStatus {
  idle,
  speaking,
  completed,
  interrupted,
  error,
}

/// Service wrapper for offline audio playback conforming to PRD 1.2 (§6.2 & §6.10)
/// Plays 100% pre-bundled offline audio assets (.mp3) from assets/audio/
class TtsService {
  final AudioPlayer _audioPlayer;
  bool _isSpeaking = false;
  bool _wasInterrupted = false;
  bool _isCompleted = false;
  String? _lastSpokenText;
  double _speechRate = 1.0;

  final List<void Function(String message)> _errorListeners = [];
  final List<void Function(AudioPlaybackStatus status)> _statusListeners = [];
  StreamSubscription? _completeSub;
  StreamSubscription? _playerStateSub;

  TtsService({AudioPlayer? audioPlayer})
      : _audioPlayer = audioPlayer ?? AudioPlayer() {
    _initAudioPlayer();
  }

  bool get isSpeaking => _isSpeaking;
  bool get wasInterrupted => _wasInterrupted;
  bool get isCompleted => _isCompleted;
  String? get lastSpokenText => _lastSpokenText;
  double get speechRate => _speechRate;
  AudioPlayer get audioPlayer => _audioPlayer;

  void _initAudioPlayer() {
    try {
      _audioPlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: false,
            contentType: AndroidContentType.speech,
            usageType: AndroidUsageType.assistanceSonification,
            audioFocus: AndroidAudioFocus.gainTransient,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
          ),
        ),
      );

      _completeSub = _audioPlayer.onPlayerComplete.listen((_) {
        _isSpeaking = false;
        _wasInterrupted = false;
        _isCompleted = true;
        AppLogger.d('Audio completed playing cleanly: $_lastSpokenText', 'TtsService');
        _notifyStatus(AudioPlaybackStatus.completed);
      });

      _playerStateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
        if (state == PlayerState.playing) {
          _isSpeaking = true;
          _notifyStatus(AudioPlaybackStatus.speaking);
        } else if (state == PlayerState.stopped || state == PlayerState.paused) {
          _isSpeaking = false;
        }
      });
    } catch (e) {
      AppLogger.w('Failed to initialize audio player context: $e', 'TtsService');
    }
  }

  /// Speak / play bundled audio for a word
  /// Every new playback halts any active speech first (two playbacks cannot overlap)
  Future<void> speak(String text, {bool focus = true}) async {
    if (text.isEmpty) return;
    final normalized = text.toLowerCase().trim();
    try {
      // Stop active speech first to prevent overlapping audio
      await stop();
      _lastSpokenText = normalized;
      _wasInterrupted = false;
      _isCompleted = false;
      _isSpeaking = true;
      _notifyStatus(AudioPlaybackStatus.speaking);

      await _audioPlayer.setPlaybackRate(_speechRate);
      final assetPath = 'audio/$normalized.mp3';
      AppLogger.d('Playing bundled audio asset: $assetPath', 'TtsService');
      await _audioPlayer.play(AssetSource(assetPath));
    } catch (e, stack) {
      _isSpeaking = false;
      _wasInterrupted = true;
      AppLogger.e('Failed to play bundled audio for word: $normalized', e, stack, 'TtsService');
      _notifyStatus(AudioPlaybackStatus.error);
      _notifyError(AppConstants.ttsAudioFailureMessage);
    }
  }

  /// Stop any active playback immediately
  /// When [markAsInterrupted] is true, records that audio was cut before completion
  Future<void> stop({bool markAsInterrupted = false}) async {
    try {
      if (_isSpeaking && markAsInterrupted) {
        _wasInterrupted = true;
      }
      await _audioPlayer.stop();
      _isSpeaking = false;
    } catch (e) {
      AppLogger.w('Failed to stop audio player: $e', 'TtsService');
    }
  }

  /// Replay interrupted audio exactly 1x if it was interrupted while waiting for an answer
  Future<bool> replayIfInterrupted() async {
    if (_wasInterrupted && !_isCompleted && _lastSpokenText != null && _lastSpokenText!.isNotEmpty) {
      AppLogger.i('Replaying interrupted audio 1x: $_lastSpokenText', 'TtsService');
      _wasInterrupted = false;
      await speak(_lastSpokenText!);
      return true;
    }
    return false;
  }

  /// Reset audio status tracking when a new word round starts
  void resetRoundStatus() {
    _wasInterrupted = false;
    _isCompleted = false;
    _lastSpokenText = null;
  }

  /// Update playback speech rate (0.5 to 2.0)
  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.5, 2.0);
    try {
      await _audioPlayer.setPlaybackRate(_speechRate);
    } catch (e) {
      AppLogger.w('Failed to set audio playback rate: $e', 'TtsService');
    }
  }

  // Listener registrations
  void addErrorListener(void Function(String message) listener) {
    if (!_errorListeners.contains(listener)) {
      _errorListeners.add(listener);
    }
  }

  void removeErrorListener(void Function(String message) listener) {
    _errorListeners.remove(listener);
  }

  void addStatusListener(void Function(AudioPlaybackStatus status) listener) {
    if (!_statusListeners.contains(listener)) {
      _statusListeners.add(listener);
    }
  }

  void removeStatusListener(void Function(AudioPlaybackStatus status) listener) {
    _statusListeners.remove(listener);
  }

  void _notifyError(String message) {
    for (final listener in List.of(_errorListeners)) {
      try {
        listener(message);
      } catch (e) {
        AppLogger.w('Error in error listener: $e', 'TtsService');
      }
    }
  }

  void _notifyStatus(AudioPlaybackStatus status) {
    for (final listener in List.of(_statusListeners)) {
      try {
        listener(status);
      } catch (e) {
        AppLogger.w('Error in status listener: $e', 'TtsService');
      }
    }
  }

  void dispose() {
    _completeSub?.cancel();
    _playerStateSub?.cancel();
    _audioPlayer.dispose();
  }
}
