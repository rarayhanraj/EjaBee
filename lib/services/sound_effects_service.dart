import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../core/utils/app_logger.dart';

/// Sound Effects & Haptic Service
class SoundEffectsService {
  final AudioPlayer _sfxPlayer;
  bool sfxEnabled = true;
  bool hapticEnabled = true;

  SoundEffectsService({AudioPlayer? sfxPlayer})
      : _sfxPlayer = sfxPlayer ?? AudioPlayer() {
    _initPlayer();
  }

  void _initPlayer() {
    try {
      _sfxPlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.assistanceSonification,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
          ),
        ),
      );
    } catch (e) {
      AppLogger.w('Failed to set SFX audio context: $e', 'SoundEffectsService');
    }
  }

  /// Play positive chime on correct spelling
  Future<void> playCorrect() async {
    if (!sfxEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/sfx_correct.wav'));
    } catch (e) {
      AppLogger.w('Failed to play correct SFX: $e', 'SoundEffectsService');
    }
  }

  /// Play gentle buzz sound and trigger haptic feedback on wrong spelling
  Future<void> playWrong() async {
    if (hapticEnabled) {
      try {
        HapticFeedback.mediumImpact();
      } catch (_) {}
    }

    if (!sfxEnabled) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/sfx_wrong.wav'));
    } catch (e) {
      AppLogger.w('Failed to play wrong SFX: $e', 'SoundEffectsService');
    }
  }

  void dispose() {
    _sfxPlayer.dispose();
  }
}
