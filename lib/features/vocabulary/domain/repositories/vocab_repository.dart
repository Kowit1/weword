import '../entities/word.dart';
import '../entities/meaning.dart';

/// Contract for CRUD operations on the user's personal vocabulary library.
///
/// Implementations handle Firestore (remote) + Hive (local cache).
abstract class VocabRepository {
  /// Save a word with only the user-selected meanings.
  Future<void> saveWord({
    required String word,
    required List<Meaning> selectedMeanings,
  });

  /// Get all saved words for the current user.
  Future<List<Word>> getWords();

  /// Delete a word by its ID.
  Future<void> deleteWord(String wordId);

  /// Sync local cache with remote (Firestore).
  Future<void> sync();
}
