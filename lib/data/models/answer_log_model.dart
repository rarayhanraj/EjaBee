/// Represents a logged user attempt in EjaBee
class AnswerLogModel {
  final int? id;
  final String attemptId; // UUID v4 unique identifier
  final String wordId; // Foreign key referencing words.word
  final String mode; // 'type' or 'choice'
  final String level; // 'easy', 'medium', 'hard'
  final String result; // 'correct', 'wrong', 'skipped'
  final bool hintUsed;
  final int durationMs;
  final int answeredAt; // Epoch timestamp in milliseconds

  const AnswerLogModel({
    this.id,
    required this.attemptId,
    required this.wordId,
    required this.mode,
    required this.level,
    required this.result,
    required this.hintUsed,
    required this.durationMs,
    required this.answeredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'attempt_id': attemptId,
      'word_id': wordId,
      'mode': mode,
      'level': level,
      'result': result,
      'hint_used': hintUsed ? 1 : 0,
      'duration_ms': durationMs,
      'answered_at': answeredAt,
    };
  }

  factory AnswerLogModel.fromMap(Map<String, dynamic> map) {
    return AnswerLogModel(
      id: map['id'] as int?,
      attemptId: map['attempt_id'] as String,
      wordId: map['word_id'] as String,
      mode: map['mode'] as String,
      level: map['level'] as String,
      result: map['result'] as String,
      hintUsed: (map['hint_used'] as int? ?? 0) == 1,
      durationMs: map['duration_ms'] as int? ?? 0,
      answeredAt: map['answered_at'] as int? ?? 0,
    );
  }
}
