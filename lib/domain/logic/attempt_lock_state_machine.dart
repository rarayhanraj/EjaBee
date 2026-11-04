import 'package:uuid/uuid.dart';

/// Pure logic Attempt Lock State Machine for bulletproof gameplay concurrency
///
/// Follows PRD §6.3:
/// 1. Generates a new attempt_id (UUID v4) whenever a new word is displayed.
/// 2. Synchronously locks the round upon receiving the first input (Cek, Done, tap option, or Skip),
///    BEFORE any asynchronous operations (such as database persistence).
/// 3. Ignores all subsequent inputs while the round is locked.
/// 4. Provides unlockRound() to recover when a non-duplicate database error occurs, allowing the user to retry.
/// 5. Ensures transition to the next word executes EXACTLY ONCE per round, guarding against simultaneous
///    screen taps and auto-advance timer expirations.
class AttemptLockStateMachine {
  final Uuid _uuid;
  String _currentAttemptId = '';
  bool _isLocked = false;
  bool _hasTransitioned = false;

  AttemptLockStateMachine({Uuid? uuid}) : _uuid = uuid ?? const Uuid() {
    startNewRound();
  }

  /// Current unique attempt_id for the active round (UUID v4)
  String get currentAttemptId => _currentAttemptId;

  /// Whether the round is currently locked against incoming submissions
  bool get isLocked => _isLocked;

  /// Whether transition to the next round has already been initiated
  bool get hasTransitioned => _hasTransitioned;

  /// Start a new round with a fresh UUID v4 attempt_id and unlocked state
  void startNewRound({String? customAttemptId}) {
    _currentAttemptId = customAttemptId ?? _uuid.v4();
    _isLocked = false;
    _hasTransitioned = false;
  }

  /// Synchronously lock the round on first input received.
  ///
  /// Returns `true` if lock was successfully acquired (this was the first input).
  /// Returns `false` if the round was already locked (input must be ignored).
  bool lockRound() {
    if (_isLocked) {
      return false; // Ignore subsequent inputs
    }
    _isLocked = true;
    return true; // Lock acquired
  }

  /// Unlock the round if a non-duplicate database write fails, allowing the user to try answering again
  void unlockRound() {
    _isLocked = false;
  }

  /// Atomic guard for advancing to the next word.
  ///
  /// Returns `true` if this caller is the first and only caller to initiate transition.
  /// Returns `false` if transition was already initiated (e.g. user tapped at the exact moment
  /// the progress bar timer elapsed).
  bool tryTransitionToNext() {
    if (_hasTransitioned) {
      return false;
    }
    _hasTransitioned = true;
    return true;
  }
}
