/// Monotonic Stopwatch duration tracker for measuring active user answering time
///
/// Follows PRD §6.3 & §6.10:
/// - Starts after screen transition finishes and input is ready (NOT when word first begins to appear).
/// - Stops upon receiving first answer (Check, Done, tap option, or Skip).
/// - Excludes time spent in background or when exit confirmation dialog is visible via pause/resume.
/// - Unanswered words produce no log.
class StopwatchTracker {
  final Stopwatch _stopwatch = Stopwatch();
  bool _hasStopped = false;
  int _recordedDurationMs = 0;

  /// Start or restart timing when word round becomes active and input is ready
  void start() {
    _stopwatch.reset();
    _stopwatch.start();
    _hasStopped = false;
    _recordedDurationMs = 0;
  }

  /// Pause timing (e.g. app sent to background, or exit confirmation dialog shown)
  void pause() {
    if (_stopwatch.isRunning && !_hasStopped) {
      _stopwatch.stop();
    }
  }

  /// Resume timing from where it left off (e.g. app returned to foreground, or user tapped "Lanjut main")
  void resume() {
    if (!_stopwatch.isRunning && !_hasStopped) {
      _stopwatch.start();
    }
  }

  /// Stop timing immediately when user submits first answer or taps Skip
  int stop() {
    if (!_hasStopped) {
      if (_stopwatch.isRunning) {
        _stopwatch.stop();
      }
      _recordedDurationMs = _stopwatch.elapsedMilliseconds;
      _hasStopped = true;
    }
    return _recordedDurationMs;
  }

  /// Current elapsed milliseconds
  int get elapsedMs => _hasStopped ? _recordedDurationMs : _stopwatch.elapsedMilliseconds;

  /// Whether the stopwatch is currently actively running
  bool get isRunning => _stopwatch.isRunning;

  /// Reset stopwatch state
  void reset() {
    _stopwatch.reset();
    _hasStopped = false;
    _recordedDurationMs = 0;
  }
}
