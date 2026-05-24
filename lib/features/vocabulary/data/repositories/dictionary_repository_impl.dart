import '../../domain/entities/meaning.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../datasources/dictionary_remote_datasource.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';

/// Implementation of [DictionaryRepository].
class DictionaryRepositoryImpl implements DictionaryRepository {
  final DictionaryRemoteDataSource _remoteDataSource;

  DictionaryRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<Meaning>> lookup(String word) async {
    try {
      return await _remoteDataSource.lookup(word);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }
}
