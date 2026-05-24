import '../entities/meaning.dart';
import '../repositories/vocab_repository.dart';

/// Use case: Save a word with only the user-selected meanings.
class SaveSelectedMeaningsUseCase {
  final VocabRepository _repository;

  SaveSelectedMeaningsUseCase(this._repository);

  Future<void> call({
    required String word,
    required List<Meaning> selectedMeanings,
  }) {
    return _repository.saveWord(
      word: word,
      selectedMeanings: selectedMeanings,
    );
  }
}
