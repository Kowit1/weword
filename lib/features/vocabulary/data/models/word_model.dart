import 'package:hive/hive.dart';

import '../../domain/entities/word.dart';
import 'meaning_model.dart';

part 'word_model.g.dart';

/// Hive-serialisable model for [Word].
///
/// Stores meanings as an embedded list (not a subcollection)
/// for simpler reads and offline caching.
@HiveType(typeId: 0)
class WordModel extends Word {
  @HiveField(0)
  final String modelId;

  @HiveField(1)
  final String modelWord;

  @HiveField(2)
  final List<MeaningModel> modelMeanings;

  @HiveField(3)
  final DateTime modelCreatedAt;

  WordModel({
    required this.modelId,
    required this.modelWord,
    required this.modelMeanings,
    required this.modelCreatedAt,
  }) : super(
          id: modelId,
          word: modelWord,
          meanings: modelMeanings,
          createdAt: modelCreatedAt,
        );

  /// Create from a Firestore document map.
  factory WordModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final meaningsRaw = map['meanings'] as List<dynamic>? ?? [];
    return WordModel(
      modelId: id,
      modelWord: map['word'] as String? ?? '',
      modelMeanings: meaningsRaw
          .map((m) => MeaningModel.fromMap(m as Map<String, dynamic>))
          .toList(),
      modelCreatedAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  /// Convert to Firestore map.
  Map<String, dynamic> toMap() => {
        'word': modelWord,
        'meanings': modelMeanings.map((m) => m.toMap()).toList(),
        'createdAt': modelCreatedAt.toIso8601String(),
      };

  /// Create from domain entity.
  factory WordModel.fromEntity(Word word) {
    return WordModel(
      modelId: word.id,
      modelWord: word.word,
      modelMeanings:
          word.meanings.map((m) => MeaningModel.fromEntity(m)).toList(),
      modelCreatedAt: word.createdAt,
    );
  }
}
