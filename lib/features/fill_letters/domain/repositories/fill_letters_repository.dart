import '../entities/fill_question.dart';

/// Contract for generating fill-the-letters questions.
abstract class FillLettersRepository {
  /// Generate [count] fill questions at the given [difficulty].
  ///
  /// Difficulty is one of: 'easy', 'medium', 'hard'.
  Future<List<FillQuestion>> generateQuestions({
    required String difficulty,
    required int count,
  });
}
