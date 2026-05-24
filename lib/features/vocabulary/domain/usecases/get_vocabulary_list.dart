import '../entities/word.dart';
import '../repositories/vocab_repository.dart';

/// Use case: Get all vocabulary words from the user's library.
class GetVocabularyListUseCase {
  final VocabRepository _repository;

  GetVocabularyListUseCase(this._repository);

  Future<List<Word>> call() => _repository.getWords();
}
