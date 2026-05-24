import '../entities/fill_question.dart';
import '../repositories/fill_letters_repository.dart';

/// Use case: Generate fill-the-letters questions.
class GenerateFillQuestionUseCase {
  final FillLettersRepository _repository;

  GenerateFillQuestionUseCase(this._repository);

  Future<List<FillQuestion>> call({
    required String difficulty,
    int count = 10,
  }) {
    return _repository.generateQuestions(
      difficulty: difficulty,
      count: count,
    );
  }
}
