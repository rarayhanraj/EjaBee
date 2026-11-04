import 'dart:math';

enum DiffType {
  match, // Correct letter in correct place (Green/Default)
  substitution, // Wrong letter typed by user (Red)
  insertion, // Extra letter user typed (Red with strikethrough)
  deletion, // Missing letter user forgot (Red dashed placeholder '_')
}

class DiffSegment {
  final String char;
  final DiffType type;

  const DiffSegment({
    required this.char,
    required this.type,
  });

  bool get isMatch => type == DiffType.match;
  bool get isError => type != DiffType.match;

  @override
  String toString() => 'DiffSegment($char, $type)';
}

/// Holds the comprehensive alignment comparison between user input and target word
class WordDiffAlignment {
  /// Segments representing the user's typed input row (with '_' placeholder for missing letters)
  final List<DiffSegment> userInputSegments;

  /// Segments representing the target word row (highlighting letters missed or substituted)
  final List<DiffSegment> targetWordSegments;

  /// Total edit distance (Levenshtein distance)
  final int distance;

  const WordDiffAlignment({
    required this.userInputSegments,
    required this.targetWordSegments,
    required this.distance,
  });

  bool get isExactMatch => distance == 0;
  bool get hasMissingLetters => userInputSegments.any((s) => s.type == DiffType.deletion);
  bool get hasExtraLetters => userInputSegments.any((s) => s.type == DiffType.insertion);
  bool get hasWrongLetters => userInputSegments.any((s) => s.type == DiffType.substitution);

  /// User-friendly label for feedback card header (e.g., 'Ejaan Tepat', 'Kurang Huruf', 'Huruf Salah', 'Kelebihan Huruf')
  String get feedbackTag {
    if (isExactMatch) return 'Ejaan Tepat';
    if (hasMissingLetters && hasWrongLetters) return 'Kurang & Salah Huruf';
    if (hasMissingLetters) return 'Kurang Huruf';
    if (hasExtraLetters) return 'Kelebihan Huruf';
    if (hasWrongLetters) return 'Huruf Salah';
    return 'Ejaan Berbeda';
  }
}

/// Pure logic engine for letter-by-letter diff comparison using sequence alignment
class LetterDiffAligner {
  LetterDiffAligner._();

  /// Align user's input with the target correct word using Needleman-Wunsch / Levenshtein alignment
  static WordDiffAlignment align({
    required String userInput,
    required String targetWord,
  }) {
    final s1 = userInput.toLowerCase().trim();
    final s2 = targetWord.toLowerCase().trim();

    final m = s1.length;
    final n = s2.length;

    // DP table for Levenshtein edit distance
    final dp = List.generate(m + 1, (_) => List.filled(n + 1, 0));

    for (int i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (int j = 0; j <= n; j++) {
      dp[0][j] = j;
    }

    for (int i = 1; i <= m; i++) {
      for (int j = 1; j <= n; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] = 1 + min(dp[i - 1][j - 1], min(dp[i - 1][j], dp[i][j - 1]));
        }
      }
    }

    final totalDistance = dp[m][n];

    // Backtrack alignment from bottom-right (m, n) to (0, 0)
    final userSegmentsReversed = <DiffSegment>[];
    final targetSegmentsReversed = <DiffSegment>[];

    int i = m;
    int j = n;

    while (i > 0 || j > 0) {
      if (i > 0 && j > 0 && s1[i - 1] == s2[j - 1]) {
        // Exact match
        userSegmentsReversed.add(DiffSegment(char: s1[i - 1], type: DiffType.match));
        targetSegmentsReversed.add(DiffSegment(char: s2[j - 1], type: DiffType.match));
        i--;
        j--;
      } else if (i > 0 && j > 0 && dp[i][j] == dp[i - 1][j - 1] + 1) {
        // Substitution (user typed wrong letter)
        userSegmentsReversed.add(DiffSegment(char: s1[i - 1], type: DiffType.substitution));
        targetSegmentsReversed.add(DiffSegment(char: s2[j - 1], type: DiffType.substitution));
        i--;
        j--;
      } else if (i > 0 && dp[i][j] == dp[i - 1][j] + 1) {
        // Insertion (user typed an extra character not in target word)
        userSegmentsReversed.add(DiffSegment(char: s1[i - 1], type: DiffType.insertion));
        i--;
      } else {
        // Deletion (user omitted a character from target word)
        // In user row, represented as a gap '_'
        userSegmentsReversed.add(const DiffSegment(char: '_', type: DiffType.deletion));
        targetSegmentsReversed.add(DiffSegment(char: s2[j - 1], type: DiffType.deletion));
        j--;
      }
    }

    return WordDiffAlignment(
      userInputSegments: userSegmentsReversed.reversed.toList(),
      targetWordSegments: targetSegmentsReversed.reversed.toList(),
      distance: totalDistance,
    );
  }
}
