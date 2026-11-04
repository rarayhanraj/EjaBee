/// Pure logic domain helper for calculating spelling statistics per PRD §6.8 & §12
class StatisticsCalculator {
  const StatisticsCalculator._();

  /// Calculates accuracy as a percentage: (correct / (correct + wrong)) * 100%.
  /// Skipped attempts are strictly excluded from answered count and accuracy formula.
  /// Returns `null` when there are 0 answered attempts (neither correct nor wrong).
  static double? calculateAccuracy({
    required int correct,
    required int wrong,
    int skipped = 0,
  }) {
    final answered = correct + wrong;
    if (answered <= 0) {
      return null;
    }
    return (correct / answered) * 100.0;
  }

  /// Formats accuracy for UI presentation:
  /// - Returns '—' if accuracy is null (no attempts answered).
  /// - Returns 'XX%' formatted to 0 decimal places if accuracy is present.
  static String formatAccuracy(double? accuracy) {
    if (accuracy == null) {
      return '—';
    }
    return '${accuracy.toStringAsFixed(0)}%';
  }
}
