import 'package:hive/hive.dart';

import '../../../../core/errors/exceptions.dart';
import '../models/word_model.dart';

/// Local data source for vocabulary using Hive.
///
/// Acts as a read cache for offline access and game performance.
class VocabLocalDataSource {
  static const String _boxName = 'vocabulary';

  /// Open or get the Hive box.
  Future<Box<WordModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<WordModel>(_boxName);
    }
    return await Hive.openBox<WordModel>(_boxName);
  }

  /// Cache a list of words (replaces all existing data).
  Future<void> cacheWords(List<WordModel> words) async {
    try {
      final box = await _box;
      await box.clear();
      final map = {for (final w in words) w.modelId: w};
      await box.putAll(map);
    } catch (e) {
      throw CacheException('Failed to cache words: $e');
    }
  }

  /// Get all cached words.
  Future<List<WordModel>> getWords() async {
    try {
      final box = await _box;
      return box.values.toList();
    } catch (e) {
      throw CacheException('Failed to read cached words: $e');
    }
  }

  /// Add or update a single word in the cache.
  Future<void> cacheWord(WordModel word) async {
    try {
      final box = await _box;
      await box.put(word.modelId, word);
    } catch (e) {
      throw CacheException('Failed to cache word: $e');
    }
  }

  /// Remove a word from the cache.
  Future<void> removeWord(String wordId) async {
    try {
      final box = await _box;
      await box.delete(wordId);
    } catch (e) {
      throw CacheException('Failed to remove cached word: $e');
    }
  }
}
