/// Represents the four quiz modes.
enum QuizMode {
  /// Word → Thai Meaning
  wordToThai,

  /// Thai Meaning → Word
  thaiToWord,

  /// Word → English Definition
  wordToDefinition,

  /// English Definition → Word
  definitionToWord,
}

/// A single quiz question with 4 answer options.
class QuizQuestion {
  final QuizMode mode;

  /// The prompt shown to the user (a word, Thai meaning, or definition).
  final String prompt;

  /// The correct answer.
  final String correctAnswer;

  /// All 4 options (including the correct answer), already shuffled.
  final List<String> options;

  const QuizQuestion({
    required this.mode,
    required this.prompt,
    required this.correctAnswer,
    required this.options,
  });
}
