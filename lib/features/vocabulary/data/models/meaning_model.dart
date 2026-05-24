import 'package:hive/hive.dart';

import '../../domain/entities/meaning.dart';

part 'meaning_model.g.dart';

/// Hive-serialisable model for [Meaning].
///
/// Also handles Firestore Map conversion.
@HiveType(typeId: 1)
class MeaningModel extends Meaning {
  @HiveField(0)
  final String modelId;

  @HiveField(1)
  final String modelThaiMeaning;

  @HiveField(2)
  final String modelEnglishDefinition;

  @HiveField(3)
  final String modelPartOfSpeech;

  MeaningModel({
    required this.modelId,
    required this.modelThaiMeaning,
    required this.modelEnglishDefinition,
    required this.modelPartOfSpeech,
  }) : super(
          id: modelId,
          thaiMeaning: modelThaiMeaning,
          englishDefinition: modelEnglishDefinition,
          partOfSpeech: modelPartOfSpeech,
        );

  /// Create from a Firestore document map.
  factory MeaningModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return MeaningModel(
      modelId: id ?? map['id'] as String? ?? '',
      modelThaiMeaning: map['thaiMeaning'] as String? ?? '',
      modelEnglishDefinition: map['englishDefinition'] as String? ?? '',
      modelPartOfSpeech: map['partOfSpeech'] as String? ?? '',
    );
  }

  /// Convert to Firestore map.
  Map<String, dynamic> toMap() => {
        'id': modelId,
        'thaiMeaning': modelThaiMeaning,
        'englishDefinition': modelEnglishDefinition,
        'partOfSpeech': modelPartOfSpeech,
      };

  /// Create from domain entity.
  factory MeaningModel.fromEntity(Meaning meaning) {
    return MeaningModel(
      modelId: meaning.id,
      modelThaiMeaning: meaning.thaiMeaning,
      modelEnglishDefinition: meaning.englishDefinition,
      modelPartOfSpeech: meaning.partOfSpeech,
    );
  }
}
