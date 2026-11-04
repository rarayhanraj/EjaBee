import '../../data/models/word_model.dart';

enum GameMode {
  type,
  choice;

  String get id => name;
  String get displayName {
    switch (this) {
      case GameMode.type:
        return 'Mode Ketik';
      case GameMode.choice:
        return 'Pilihan Ganda';
    }
  }
}

enum GameLevel {
  easy,
  medium,
  hard;

  String get id => name;
  String get displayName {
    switch (this) {
      case GameLevel.easy:
        return 'Mudah';
      case GameLevel.medium:
        return 'Sedang';
      case GameLevel.hard:
        return 'Sulit';
    }
  }

  String get cefrDescription {
    switch (this) {
      case GameLevel.easy:
        return 'Level A1 - A2 (Kata Dasar)';
      case GameLevel.medium:
        return 'Level B1 - B2 (Menengah)';
      case GameLevel.hard:
        return 'Level C1 - C2 (Lanjutan)';
    }
  }
}

enum AttemptResult {
  correct,
  wrong,
  skipped;

  String get id => name;
}

/// Holds active round state in memory
class CurrentRoundState {
  final WordModel word;
  final String attemptId; // Unique UUID v4 for this round
  final GameMode mode;
  final GameLevel level;
  final List<String> choiceOptions; // 4 shuffled options if choice mode
  final bool hintUsed;
  final bool isLocked; // Attempt lock state machine: true during evaluation & async log
  final String? inputAnswer;
  final AttemptResult? result;

  const CurrentRoundState({
    required this.word,
    required this.attemptId,
    required this.mode,
    required this.level,
    this.choiceOptions = const [],
    this.hintUsed = false,
    this.isLocked = false,
    this.inputAnswer,
    this.result,
  });

  CurrentRoundState copyWith({
    WordModel? word,
    String? attemptId,
    GameMode? mode,
    GameLevel? level,
    List<String>? choiceOptions,
    bool? hintUsed,
    bool? isLocked,
    String? inputAnswer,
    AttemptResult? result,
  }) {
    return CurrentRoundState(
      word: word ?? this.word,
      attemptId: attemptId ?? this.attemptId,
      mode: mode ?? this.mode,
      level: level ?? this.level,
      choiceOptions: choiceOptions ?? this.choiceOptions,
      hintUsed: hintUsed ?? this.hintUsed,
      isLocked: isLocked ?? this.isLocked,
      inputAnswer: inputAnswer ?? this.inputAnswer,
      result: result ?? this.result,
    );
  }
}
