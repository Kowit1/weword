import '../entities/meaning.dart';

/// Contract for looking up words in an external dictionary API.
///
/// Returns raw meanings (all available) — the user then picks
/// which ones to save.
abstract class DictionaryRepository {
  /// Look up a word and return all available meanings.
  Future<List<Meaning>> lookup(String word);
}
