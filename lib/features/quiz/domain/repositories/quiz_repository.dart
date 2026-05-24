import '../entities/quiz_question.dart';

/// Contract for generating quiz questions from the user's library.
abstract class QuizRepository {
  /// Generate [count] quiz questions for the given [mode].
  ///
  /// Throws if the library has fewer than 4 meanings (not enough
  /// to generate 4 unique options per question).
  Future<List<QuizQuestion>> generateQuiz({
    required QuizMode mode,
    required int count,
  });
}
