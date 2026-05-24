import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../../../vocabulary/domain/repositories/vocab_repository.dart';
import '../../../vocabulary/domain/entities/meaning.dart';
import '../../../vocabulary/domain/entities/word.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/quiz_helpers.dart';

/// Generates quiz questions from the user's saved vocabulary.
///
/// Questions are generated from meanings, not words — so one word
/// with 3 meanings can yield 3 separate questions.
class QuizRepositoryImpl implements QuizRepository {
  final VocabRepository _vocabRepository;

  QuizRepositoryImpl(this._vocabRepository);

  @override
  Future<List<QuizQuestion>> generateQuiz({
    required QuizMode mode,
    required int count,
  }) async {
    final words = await _vocabRepository.getWords();

    // Flatten all meanings with their parent word for context.
    final entries = <_MeaningEntry>[];
    for (final word in words) {
      for (final meaning in word.meanings) {
        entries.add(_MeaningEntry(word: word, meaning: meaning));
      }
    }

    if (entries.length < 4) {
      throw const ServerFailure(
        'Need at least 4 meanings in your library to play.',
      );
    }

    // Shuffle and take up to [count] entries as question sources.
    final shuffled = QuizHelpers.shuffled(entries);
    final questionEntries = shuffled.take(count).toList();

    return questionEntries.map((entry) {
      return _buildQuestion(entry, entries, mode);
    }).toList();
  }

  QuizQuestion _buildQuestion(
    _MeaningEntry correct,
    List<_MeaningEntry> allEntries,
    QuizMode mode,
  ) {
    String prompt;
    String correctAnswer;
    List<String> Function(_MeaningEntry) answerExtractor;

    switch (mode) {
      case QuizMode.wordToThai:
        prompt = correct.word.word;
        correctAnswer = correct.meaning.thaiMeaning;
        answerExtractor = (e) => [e.meaning.thaiMeaning];
        break;
      case QuizMode.thaiToWord:
        prompt = correct.meaning.thaiMeaning;
        correctAnswer = correct.word.word;
        answerExtractor = (e) => [e.word.word];
        break;
      case QuizMode.wordToDefinition:
        prompt = correct.word.word;
        correctAnswer = correct.meaning.englishDefinition;
        answerExtractor = (e) => [e.meaning.englishDefinition];
        break;
      case QuizMode.definitionToWord:
        prompt = correct.meaning.englishDefinition;
        correctAnswer = correct.word.word;
        answerExtractor = (e) => [e.word.word];
        break;
    }

    // Pick 3 wrong answers (unique, not matching the correct answer).
    final wrongPool = allEntries
        .where((e) => answerExtractor(e).first != correctAnswer)
        .toList();
    final wrongAnswers = QuizHelpers.pickRandom(
      wrongPool.map((e) => answerExtractor(e).first).toSet().toList(),
      count: 3,
    );

    final options = QuizHelpers.shuffled([correctAnswer, ...wrongAnswers]);

    return QuizQuestion(
      mode: mode,
      prompt: prompt,
      correctAnswer: correctAnswer,
      options: options,
    );
  }
}

/// Internal helper to pair a meaning with its parent word.
class _MeaningEntry {
  final Word word;
  final Meaning meaning;

  const _MeaningEntry({required this.word, required this.meaning});
}
