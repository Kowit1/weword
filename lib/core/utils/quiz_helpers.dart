import 'dart:math';

/// Helpers for quiz question generation and letter masking.
class QuizHelpers {
  QuizHelpers._();

  static final _random = Random();

  /// Pick [count] random items from [source], excluding [exclude].
  /// Used to generate wrong answer choices for quizzes.
  static List<T> pickRandom<T>(
    List<T> source, {
    required int count,
    T? exclude,
  }) {
    final pool = exclude != null
        ? source.where((e) => e != exclude).toList()
        : List<T>.from(source);
    pool.shuffle(_random);
    return pool.take(count).toList();
  }

  /// Shuffle a list and return a new copy.
  static List<T> shuffled<T>(List<T> list) {
    final copy = List<T>.from(list);
    copy.shuffle(_random);
    return copy;
  }

  /// Mask letters in a word based on difficulty.
  ///
  /// [revealRatio] controls how many letters stay visible:
  /// - Easy   ≈ 0.6 (60% revealed)
  /// - Medium ≈ 0.4 (40% revealed)
  /// - Hard   ≈ 0.2 (20% revealed)
  ///
  /// Returns a list of characters where hidden letters are replaced with null.
  static List<String?> maskWord(String word, {required double revealRatio}) {
    final letters = word.split('');
    final totalLetters = letters.length;
    final revealCount = (totalLetters * revealRatio).ceil().clamp(1, totalLetters);

    // Build list of indices, shuffle, and pick which ones to reveal.
    final indices = List<int>.generate(totalLetters, (i) => i);
    indices.shuffle(_random);
    final revealedIndices = indices.take(revealCount).toSet();

    return List<String?>.generate(
      totalLetters,
      (i) => revealedIndices.contains(i) ? letters[i] : null,
    );
  }

  /// Difficulty name → reveal ratio mapping.
  static double revealRatioForDifficulty(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 0.6;
      case 'medium':
        return 0.4;
      case 'hard':
        return 0.2;
      default:
        return 0.4;
    }
  }
}
