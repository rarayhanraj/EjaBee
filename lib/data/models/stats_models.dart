/// Data Transfer Objects for the Statistics Feature (PRD §6.8 / Redesign v3)
library;

/// Summary of accuracy metrics for a given mode and level
class AccuracySummary {
  final int correct;
  final int wrong;
  final int skipped;
  final int answered; // correct + wrong
  final double? accuracyPercentage; // null if answered == 0

  const AccuracySummary({
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.answered,
    this.accuracyPercentage,
  });

  factory AccuracySummary.empty() => const AccuracySummary(
        correct: 0,
        wrong: 0,
        skipped: 0,
        answered: 0,
        accuracyPercentage: null,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AccuracySummary &&
          runtimeType == other.runtimeType &&
          correct == other.correct &&
          wrong == other.wrong &&
          skipped == other.skipped &&
          answered == other.answered &&
          accuracyPercentage == other.accuracyPercentage;

  @override
  int get hashCode =>
      correct.hashCode ^
      wrong.hashCode ^
      skipped.hashCode ^
      answered.hashCode ^
      accuracyPercentage.hashCode;
}

/// A word that has been mastered (answered 'correct' in the last 3 non-skipped attempts)
class MasteredWordItem {
  final String word;
  final String level; // words.level
  final String meaningId; // words.meaning_id
  final int lastAnsweredAt; // answered_at epoch of latest attempt

  const MasteredWordItem({
    required this.word,
    required this.level,
    required this.meaningId,
    required this.lastAnsweredAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MasteredWordItem &&
          runtimeType == other.runtimeType &&
          word == other.word &&
          level == other.level &&
          meaningId == other.meaningId &&
          lastAnsweredAt == other.lastAnsweredAt;

  @override
  int get hashCode =>
      word.hashCode ^
      level.hashCode ^
      meaningId.hashCode ^
      lastAnsweredAt.hashCode;
}

/// A word frequently answered wrong (wrong_count > 0, total_attempts >= 2, words.is_active = 1, not mastered)
class FrequentMistakeItem {
  final String word;
  final String level; // words.level
  final String meaningId; // words.meaning_id
  final int wrongCount;
  final int totalAttempts; // correct + wrong

  const FrequentMistakeItem({
    required this.word,
    required this.level,
    required this.meaningId,
    required this.wrongCount,
    required this.totalAttempts,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrequentMistakeItem &&
          runtimeType == other.runtimeType &&
          word == other.word &&
          level == other.level &&
          meaningId == other.meaningId &&
          wrongCount == other.wrongCount &&
          totalAttempts == other.totalAttempts;

  @override
  int get hashCode =>
      word.hashCode ^
      level.hashCode ^
      meaningId.hashCode ^
      wrongCount.hashCode ^
      totalAttempts.hashCode;
}
