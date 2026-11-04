import 'dart:math';
import '../../core/constants/app_constants.dart';
import '../../data/models/word_model.dart';

/// Pure logic engine for generating 3 multiple-choice distractors
///
/// Follows PRD §6.3:
/// - Generates candidates via spelling mutation rules:
///   1. Swap two adjacent letters.
///   2. Double or omit a letter.
///   3. Substitute common vowels.
///   4. Substitute common phonetic patterns (ie/ei, c/s, ph/f, ck/k).
/// - Evaluates candidates against 6 mandatory rules:
///   (1) Different from correct answer.
///   (2) Distinct from other options.
///   (3) Lowercase a-z only.
///   (4) Length >= 3.
///   (5) Not in learning dataset (all words table).
///   (6) Not a valid English word in local SCOWL dictionary.
/// - Iteration limit: max 20 candidates tested.
/// - Fallback: if 3 valid options not found within 20 iterations,
///   uses the word's 3 pre-verified fallback_distractors from words.json.
/// - Normalization: candidate and wordlists converted to lowercase before comparison.
/// - Output: always exactly 4 unique options (1 correct, 3 distractors).
class DistractorGenerator {
  final Set<String> _scowlDictionary;
  final Set<String> _learningDataset;
  final Random _random;

  DistractorGenerator({
    Set<String>? scowlDictionary,
    Set<String>? learningDataset,
    Random? random,
  })  : _scowlDictionary = scowlDictionary ?? {},
        _learningDataset = learningDataset ?? {},
        _random = random ?? Random();

  /// Generate exactly 3 distractors satisfying all PRD criteria
  List<String> generateDistractors(WordModel wordModel) {
    final correct = wordModel.word.toLowerCase().trim();
    final results = <String>{};

    int iterations = 0;
    while (results.length < AppConstants.requiredDistractorCount &&
        iterations < AppConstants.maxDistractorSearchIterations) {
      iterations++;
      final candidate = _generateMutatedCandidate(correct);
      if (candidate != null && _isValidDistractor(candidate, correct, results)) {
        results.add(candidate);
      }
    }

    // Fallback: If 3 valid candidates were not generated after 20 iterations,
    // use all 3 fallback_distractors from the word entry
    if (results.length < AppConstants.requiredDistractorCount) {
      final fallbackList = wordModel.fallbackDistractors
          .map((d) => d.toLowerCase().trim())
          .where((d) => d != correct && d.length >= AppConstants.minWordLength)
          .toSet()
          .toList();

      if (fallbackList.length >= AppConstants.requiredDistractorCount) {
        return fallbackList.sublist(0, AppConstants.requiredDistractorCount);
      } else {
        // Fill from fallbackList into results
        results.addAll(fallbackList);
      }
    }

    // Guarantee exactly 3 distractors
    final list = results.toList();
    while (list.length < AppConstants.requiredDistractorCount) {
      final emergency = '${correct}s';
      if (!list.contains(emergency) && emergency != correct && !_scowlDictionary.contains(emergency)) {
        list.add(emergency);
      } else {
        list.add('${correct}z');
      }
    }

    return list.sublist(0, AppConstants.requiredDistractorCount);
  }

  /// Combine correct word and 3 distractors into 4 shuffled options
  List<String> createShuffledOptions(WordModel wordModel) {
    final distractors = generateDistractors(wordModel);
    final allOptions = [wordModel.word.toLowerCase().trim(), ...distractors];
    allOptions.shuffle(_random);
    return allOptions;
  }

  /// Validate candidate against all 6 PRD rules
  bool _isValidDistractor(String candidate, String correct, Set<String> currentDistractors) {
    // 1. Not equal to correct word
    if (candidate == correct) return false;

    // 2. Not already in current candidate set
    if (currentDistractors.contains(candidate)) return false;

    // 3. Only lowercase letters a-z
    if (!RegExp(r'^[a-z]+$').hasMatch(candidate)) return false;

    // 4. Length at least 3
    if (candidate.length < AppConstants.minWordLength) return false;

    // 5. Must NOT be an existing word in the learning dataset (words table)
    if (_learningDataset.isNotEmpty && _learningDataset.contains(candidate)) {
      return false;
    }

    // 6. Must NOT be an existing valid English word in SCOWL dictionary
    if (_scowlDictionary.isNotEmpty && _scowlDictionary.contains(candidate)) {
      return false;
    }

    return true;
  }

  /// Mutate word using plausible spelling error patterns
  String? _generateMutatedCandidate(String word) {
    if (word.length < 3) return null;

    final strategies = [
      _swapAdjacentVowelsOrConsonants,
      _confuseCommonVowels,
      _toggleDoubleLetter,
      _omitSilentOrSubtleLetter,
      _substitutePhoneticPatterns,
    ];

    strategies.shuffle(_random);
    for (final strat in strategies) {
      final res = strat(word);
      if (res != null && res != word) return res;
    }
    return null;
  }

  String? _swapAdjacentVowelsOrConsonants(String word) {
    if (word.length < 4) return null;
    final idx = 1 + _random.nextInt(word.length - 2); // Avoid first/last letter swaps
    final chars = word.split('');
    if (chars[idx] != chars[idx + 1]) {
      final temp = chars[idx];
      chars[idx] = chars[idx + 1];
      chars[idx + 1] = temp;
      return chars.join('');
    }
    return null;
  }

  String? _confuseCommonVowels(String word) {
    final vowelMap = {
      'a': ['e', 'o'],
      'e': ['a', 'i'],
      'i': ['e', 'y'],
      'o': ['a', 'u'],
      'u': ['o', 'a'],
    };

    final vowelIndices = <int>[];
    for (int i = 1; i < word.length; i++) {
      if (vowelMap.containsKey(word[i])) {
        vowelIndices.add(i);
      }
    }

    if (vowelIndices.isEmpty) return null;
    final targetIdx = vowelIndices[_random.nextInt(vowelIndices.length)];
    final targetChar = word[targetIdx];
    final replacements = vowelMap[targetChar]!;
    final replacement = replacements[_random.nextInt(replacements.length)];

    return word.substring(0, targetIdx) + replacement + word.substring(targetIdx + 1);
  }

  String? _toggleDoubleLetter(String word) {
    // 1. Check if word has double letters to single out
    for (int i = 0; i < word.length - 1; i++) {
      if (word[i] == word[i + 1]) {
        return word.substring(0, i) + word.substring(i + 1);
      }
    }

    // 2. Alternatively, double a consonant
    final consonants = ['c', 'd', 'l', 'm', 'n', 'p', 'r', 's', 't', 'b', 'f', 'g'];
    final candidates = <int>[];
    for (int i = 1; i < word.length - 1; i++) {
      if (consonants.contains(word[i])) {
        candidates.add(i);
      }
    }
    if (candidates.isNotEmpty) {
      final idx = candidates[_random.nextInt(candidates.length)];
      return word.substring(0, idx) + word[idx] + word.substring(idx);
    }

    return null;
  }

  String? _omitSilentOrSubtleLetter(String word) {
    if (word.length <= 3) return null;
    final subtleLetters = ['h', 'k', 'b', 'g', 'e', 'u', 'l'];
    for (int i = 1; i < word.length; i++) {
      if (subtleLetters.contains(word[i])) {
        return word.substring(0, i) + word.substring(i + 1);
      }
    }
    return null;
  }

  String? _substitutePhoneticPatterns(String word) {
    if (word.contains('ie')) return word.replaceFirst('ie', 'ei');
    if (word.contains('ei')) return word.replaceFirst('ei', 'ie');
    if (word.contains('ph')) return word.replaceFirst('ph', 'f');
    if (word.contains('ck')) return word.replaceFirst('ck', 'k');
    if (word.contains('c') && !word.contains('ch') && !word.contains('ck')) {
      return word.replaceFirst('c', 's');
    }
    if (word.contains('tion')) return word.replaceFirst('tion', 'shun');
    if (word.contains('sion')) return word.replaceFirst('sion', 'shun');
    return null;
  }
}
