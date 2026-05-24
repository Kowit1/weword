import '../entities/meaning.dart';
import '../repositories/dictionary_repository.dart';

/// Use case: Look up a word in the dictionary API.
class LookupWordUseCase {
  final DictionaryRepository _repository;

  LookupWordUseCase(this._repository);

  /// Returns all available meanings for [word].
  Future<List<Meaning>> call(String word) => _repository.lookup(word);
}
