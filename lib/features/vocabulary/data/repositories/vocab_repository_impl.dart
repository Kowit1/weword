import 'package:uuid/uuid.dart';

import '../../domain/entities/meaning.dart';
import '../../domain/entities/word.dart';
import '../../domain/repositories/vocab_repository.dart';
import '../datasources/vocab_local_datasource.dart';
import '../datasources/vocab_remote_datasource.dart';
import '../models/meaning_model.dart';
import '../models/word_model.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';

/// Implementation of [VocabRepository].
///
/// Strategy:
/// - Writes go to Firestore first (if online), then update local cache.
/// - Reads try Firestore first (if online), fall back to Hive cache.
/// - [sync] fetches all remote data and replaces the local cache.
class VocabRepositoryImpl implements VocabRepository {
  final VocabRemoteDataSource _remoteDataSource;
  final VocabLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;
  static const _uuid = Uuid();

  VocabRepositoryImpl(
    this._remoteDataSource,
    this._localDataSource,
    this._networkInfo,
  );

  @override
  Future<void> saveWord({
    required String word,
    required List<Meaning> selectedMeanings,
  }) async {
    final wordModel = WordModel(
      modelId: _uuid.v4(),
      modelWord: word.toLowerCase().trim(),
      modelMeanings:
          selectedMeanings.map((m) => MeaningModel.fromEntity(m)).toList(),
      modelCreatedAt: DateTime.now(),
    );

    // Always cache locally.
    await _localDataSource.cacheWord(wordModel);

    // Save to Firestore if online.
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.saveWord(wordModel);
      } on ServerException catch (e) {
        // Saved locally — will sync later.
        throw ServerFailure(e.message);
      }
    }
  }

  @override
  Future<List<Word>> getWords() async {
    if (await _networkInfo.isConnected) {
      try {
        final remoteWords = await _remoteDataSource.getWords();
        // Update local cache with fresh remote data.
        await _localDataSource.cacheWords(remoteWords);
        return remoteWords;
      } on ServerException {
        // Fall back to cache on error.
        return await _localDataSource.getWords();
      }
    } else {
      return await _localDataSource.getWords();
    }
  }

  @override
  Future<void> deleteWord(String wordId) async {
    await _localDataSource.removeWord(wordId);

    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.deleteWord(wordId);
      } on ServerException catch (e) {
        throw ServerFailure(e.message);
      }
    }
  }

  @override
  Future<void> sync() async {
    if (await _networkInfo.isConnected) {
      try {
        final remoteWords = await _remoteDataSource.getWords();
        await _localDataSource.cacheWords(remoteWords);
      } on ServerException catch (e) {
        throw ServerFailure(e.message);
      }
    }
  }
}
