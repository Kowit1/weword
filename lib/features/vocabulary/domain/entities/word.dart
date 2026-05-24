import 'meaning.dart';

/// Domain entity for a vocabulary word.
///
/// A word holds multiple [Meaning] entries — only the ones
/// the user explicitly selected when adding the word.
class Word {
  final String id;
  final String word;
  final List<Meaning> meanings;
  final DateTime createdAt;

  const Word({
    required this.id,
    required this.word,
    required this.meanings,
    required this.createdAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Word && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
