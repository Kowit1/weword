import '../../domain/entities/fill_question.dart';
import '../../domain/repositories/fill_letters_repository.dart';
import '../../../vocabulary/domain/repositories/vocab_repository.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/quiz_helpers.dart';

/// Generates fill-the-letters questions from saved vocabulary.
class FillLettersRepositoryImpl implements FillLettersRepository {
  final VocabRepository _vocabRepository;

  FillLettersRepositoryImpl(this._vocabRepository);

  @override
  Future<List<FillQuestion>> generateQuestions({
    required String difficulty,
    required int count,
  }) async {
    final words = await _vocabRepository.getWords();

    if (words.isEmpty) {
      throw const ServerFailure(
        'Add some words to your library first.',
      );
    }

    // Flatten word-meaning pairs and shuffle.
    final pairs = <_WordMeaningPair>[];
    for (final word in words) {
      for (final meaning in word.meanings) {
        pairs.add(_WordMeaningPair(
          word: word.word,
          meaningClue: meaning.thaiMeaning.isNotEmpty
              ? meaning.thaiMeaning
              : meaning.englishDefinition,
        ));
      }
    }

    final shuffled = QuizHelpers.shuffled(pairs);
    final selected = shuffled.take(count).toList();

    final revealRatio = QuizHelpers.revealRatioForDifficulty(difficulty);

    return selected.map((pair) {
      final masked = QuizHelpers.maskWord(pair.word, revealRatio: revealRatio);
      return FillQuestion(
        meaningClue: pair.meaningClue,
        correctWord: pair.word,
        maskedLetters: masked,
      );
    }).toList();
  }
}

class _WordMeaningPair {
  final String word;
  final String meaningClue;

  const _WordMeaningPair({required this.word, required this.meaningClue});
}
