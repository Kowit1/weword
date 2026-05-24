/// Domain entity for a single meaning of a word.
///
/// Each word can have multiple meanings. Quizzes generate questions
/// from individual meanings, not from words directly.
class Meaning {
  final String id;
  final String thaiMeaning;
  final String englishDefinition;
  final String partOfSpeech;

  const Meaning({
    required this.id,
    required this.thaiMeaning,
    required this.englishDefinition,
    required this.partOfSpeech,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Meaning &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
