import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/fill_question.dart';
import '../../domain/usecases/generate_fill_question.dart';
import '../../../injection.dart' show sl;

/// State for the fill-the-letters game.
class FillLettersState {
  final bool isLoading;
  final String? error;
  final List<FillQuestion> questions;
  final int currentIndex;
  final int correctCount;
  final Map<int, String> userInputs; // position → letter entered
  final bool isChecked;
  final bool isCorrect;
  final bool isFinished;

  const FillLettersState({
    this.isLoading = false,
    this.error,
    this.questions = const [],
    this.currentIndex = 0,
    this.correctCount = 0,
    this.userInputs = const {},
    this.isChecked = false,
    this.isCorrect = false,
    this.isFinished = false,
  });

  FillLettersState copyWith({
    bool? isLoading,
    String? error,
    List<FillQuestion>? questions,
    int? currentIndex,
    int? correctCount,
    Map<int, String>? userInputs,
    bool? isChecked,
    bool? isCorrect,
    bool? isFinished,
  }) {
    return FillLettersState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      userInputs: userInputs ?? this.userInputs,
      isChecked: isChecked ?? this.isChecked,
      isCorrect: isCorrect ?? this.isCorrect,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  FillQuestion? get currentQuestion =>
      currentIndex < questions.length ? questions[currentIndex] : null;

  int get totalQuestions => questions.length;
}

/// ViewModel for the fill-the-letters game.
class FillLettersViewModel extends StateNotifier<FillLettersState> {
  final GenerateFillQuestionUseCase _generateQuestions;

  FillLettersViewModel({required GenerateFillQuestionUseCase generateQuestions})
      : _generateQuestions = generateQuestions,
        super(const FillLettersState());

  /// Start a new game at the given difficulty.
  Future<void> startGame(String difficulty, {int count = 10}) async {
    state = const FillLettersState(isLoading: true);
    try {
      final questions =
          await _generateQuestions(difficulty: difficulty, count: count);
      state = FillLettersState(questions: questions);
    } catch (e) {
      state = FillLettersState(error: e.toString());
    }
  }

  /// User enters a letter at a specific position.
  void enterLetter(int position, String letter) {
    if (state.isChecked) return;
    final updated = Map<int, String>.from(state.userInputs);
    updated[position] = letter.toLowerCase();
    state = state.copyWith(userInputs: updated);
  }

  /// Check if the current answer is correct.
  void checkAnswer() {
    final question = state.currentQuestion;
    if (question == null) return;

    // Build the complete word from revealed + user input.
    final word = question.correctWord.toLowerCase();
    final letters = question.maskedLetters;

    bool correct = true;
    for (int i = 0; i < letters.length; i++) {
      if (letters[i] == null) {
        final userLetter = state.userInputs[i]?.toLowerCase() ?? '';
        if (userLetter != word[i]) {
          correct = false;
          break;
        }
      }
    }

    state = state.copyWith(
      isChecked: true,
      isCorrect: correct,
      correctCount: correct ? state.correctCount + 1 : state.correctCount,
    );
  }

  /// Move to the next question.
  void nextQuestion() {
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      state = state.copyWith(isFinished: true);
    } else {
      state = state.copyWith(
        currentIndex: nextIndex,
        userInputs: {},
        isChecked: false,
        isCorrect: false,
      );
    }
  }
}

/// Riverpod provider for the fill letters view model.
final fillLettersProvider =
    StateNotifierProvider<FillLettersViewModel, FillLettersState>((ref) {
  return FillLettersViewModel(
    generateQuestions: sl<GenerateFillQuestionUseCase>(),
  );
});
