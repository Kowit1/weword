import '../repositories/vocab_repository.dart';

/// Use case: Sync local vocabulary cache with Firestore.
class SyncVocabularyUseCase {
  final VocabRepository _repository;

  SyncVocabularyUseCase(this._repository);

  Future<void> call() => _repository.sync();
}
