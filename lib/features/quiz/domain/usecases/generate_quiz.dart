import '../entities/quiz_question.dart';
import '../repositories/quiz_repository.dart';

/// Use case: Generate a set of quiz questions.
class GenerateQuizUseCase {
  final QuizRepository _repository;

  GenerateQuizUseCase(this._repository);

  Future<List<QuizQuestion>> call({
    required QuizMode mode,
    int count = 10,
  }) {
    return _repository.generateQuiz(mode: mode, count: count);
  }
}
