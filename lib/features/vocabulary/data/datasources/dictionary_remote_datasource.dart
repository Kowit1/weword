import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/meaning_model.dart';

/// Queries the Free Dictionary API and returns all available meanings.
///
/// NOTE: The free API does not return Thai translations.
/// Thai meanings must be provided by the user during the selection step
/// or via a separate translation service. For now, thaiMeaning is left
/// empty and the UI will prompt the user to enter it.
class DictionaryRemoteDataSource {
  final Dio _dio;
  static const _uuid = Uuid();

  DictionaryRemoteDataSource(this._dio);

  /// Look up [word] and return all meanings found in the API.
  Future<List<MeaningModel>> lookup(String word) async {
    try {
      final response = await _dio.get(ApiEndpoints.wordLookup(word));
      final data = response.data as List<dynamic>;

      final meanings = <MeaningModel>[];

      for (final entry in data) {
        final entryMap = entry as Map<String, dynamic>;
        final entryMeanings = entryMap['meanings'] as List<dynamic>? ?? [];

        for (final meaningGroup in entryMeanings) {
          final group = meaningGroup as Map<String, dynamic>;
          final partOfSpeech = group['partOfSpeech'] as String? ?? '';
          final definitions = group['definitions'] as List<dynamic>? ?? [];

          for (final def in definitions) {
            final defMap = def as Map<String, dynamic>;
            final definition = defMap['definition'] as String? ?? '';

            meanings.add(MeaningModel(
              modelId: _uuid.v4(),
              modelThaiMeaning: '', // User will provide Thai meaning
              modelEnglishDefinition: definition,
              modelPartOfSpeech: partOfSpeech,
            ));
          }
        }
      }

      return meanings;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const ServerException('Word not found');
      }
      throw ServerException(e.message ?? 'Dictionary API error');
    } catch (e) {
      throw ServerException('Unexpected error: $e');
    }
  }
}
