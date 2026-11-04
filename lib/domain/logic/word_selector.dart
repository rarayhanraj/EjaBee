import 'dart:math';
import '../../core/constants/app_constants.dart';
import '../../data/models/word_model.dart';

/// Pure logic engine for selecting words with session anti-repetition window
///
/// Follows PRD §6.7:
/// - Selects randomly from active words (is_active = true) in the chosen level.
/// - Anti-repetition window: 10 most recent words in the current session.
/// - Adaptive window sizing: min(10, floor(n / 2)), where n is the number of active words in level.
/// - Gradual FIFO relaxation: if all candidates are restricted by window, pop the oldest word
///   one by one until candidate(s) become available.
class WordSelector {
  final List<WordModel> _wordsPool;
  final List<String> _recentWords = [];
  final Random _random;
  final Map<String, int> _mistakeCounts;

  WordSelector({
    required List<WordModel> wordsPool,
    Random? random,
    Map<String, int>? mistakeCounts,
  })  : _wordsPool = List.unmodifiable(wordsPool.where((w) => w.isActive)),
        _random = random ?? Random(),
        _mistakeCounts = mistakeCounts != null
            ? Map.unmodifiable(mistakeCounts)
            : const {};

  /// Calculate adaptive window size: min(10, floor(n / 2))
  int get windowSize {
    final n = _wordsPool.length;
    if (n <= 1) return 0;
    return min(AppConstants.defaultSessionWindowSize, n ~/ 2);
  }

  /// Current history of recent words in this session (FIFO queue)
  List<String> get recentWords => List.unmodifiable(_recentWords);

  /// Select the next word avoiding recently played words, with mistake-weighted repetition
  WordModel? nextWord() {
    if (_wordsPool.isEmpty) return null;
    if (_wordsPool.length == 1) return _wordsPool.first;

    final currentWindowSize = windowSize;

    // 1. Filter available candidates not currently in recent window
    var candidates = _wordsPool.where((w) {
      return !_recentWords.contains(w.word.toLowerCase());
    }).toList();

    // 2. Gradual FIFO relaxation if all candidates were exhausted
    while (candidates.isEmpty && _recentWords.isNotEmpty) {
      _recentWords.removeAt(0); // Pop the oldest word
      candidates = _wordsPool.where((w) {
        return !_recentWords.contains(w.word.toLowerCase());
      }).toList();
    }

    // 3. Fallback if pool is exhausted, selecting with mistake weighting
    final WordModel selected;
    if (candidates.isNotEmpty) {
      selected = _selectWeighted(candidates);
    } else {
      selected = _selectWeighted(_wordsPool);
    }

    // 4. Update FIFO recent window
    final selectedKey = selected.word.toLowerCase().trim();
    _recentWords.add(selectedKey);
    while (_recentWords.length > currentWindowSize && _recentWords.isNotEmpty) {
      _recentWords.removeAt(0);
    }

    return selected;
  }

  WordModel _selectWeighted(List<WordModel> pool) {
    if (_mistakeCounts.isEmpty) {
      return pool[_random.nextInt(pool.length)];
    }

    // Weight formula: 1 + min(mistakeCount * 2, 8)
    int totalWeight = 0;
    final List<int> weights = [];
    for (final w in pool) {
      final mistakes = _mistakeCounts[w.word.toLowerCase().trim()] ?? 0;
      final weight = 1 + min<int>(mistakes * 2, 8);
      totalWeight += weight;
      weights.add(totalWeight);
    }

    if (totalWeight <= 0) {
      return pool[_random.nextInt(pool.length)];
    }

    final randVal = _random.nextInt(totalWeight);
    for (int i = 0; i < pool.length; i++) {
      if (randVal < weights[i]) {
        return pool[i];
      }
    }
    return pool.last;
  }

  /// Reset session anti-repetition window
  void reset() {
    _recentWords.clear();
  }
}
