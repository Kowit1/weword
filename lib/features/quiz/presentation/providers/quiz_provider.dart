import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/quiz_question.dart';
import '../../domain/usecases/generate_quiz.dart';
import '../../../injection.dart' show sl;

/// State for the quiz game.
class QuizState {
  final bool isLoading;
  final String? error;
  final List<QuizQuestion> questions;
  final int currentIndex;
  final int correctCount;
  final String? selectedAnswer;
  final bool isFinished;

  const QuizState({
    this.isLoading = false,
    this.error,
    this.questions = const [],
    this.currentIndex = 0,
    this.correctCount = 0,
    this.selectedAnswer,
    this.isFinished = false,
  });

  QuizState copyWith({
    bool? isLoading,
    String? error,
    List<QuizQuestion>? questions,
    int? currentIndex,
    int? correctCount,
    String? selectedAnswer,
    bool? isFinished,
  }) {
    return QuizState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      selectedAnswer: selectedAnswer,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  QuizQuestion? get currentQuestion =>
      currentIndex < questions.length ? questions[currentIndex] : null;

  int get totalQuestions => questions.length;
}

/// ViewModel for the quiz game.
class QuizViewModel extends StateNotifier<QuizState> {
  final GenerateQuizUseCase _generateQuiz;

  QuizViewModel({required GenerateQuizUseCase generateQuiz})
      : _generateQuiz = generateQuiz,
        super(const QuizState());

  /// Start a new quiz with the given mode.
  Future<void> startQuiz(QuizMode mode, {int count = 10}) async {
    state = const QuizState(isLoading: true);
    try {
      final questions = await _generateQuiz(mode: mode, count: count);
      state = QuizState(questions: questions);
    } catch (e) {
      state = QuizState(error: e.toString());
    }
  }

  /// Select an answer for the current question.
  void selectAnswer(String answer) {
    if (state.selectedAnswer != null) return; // Already answered.
    final isCorrect = answer == state.currentQuestion?.correctAnswer;
    state = state.copyWith(
      selectedAnswer: answer,
      correctCount: isCorrect ? state.correctCount + 1 : state.correctCount,
    );
  }

  /// Move to the next question.
  void nextQuestion() {
    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      state = state.copyWith(isFinished: true, selectedAnswer: null);
    } else {
      state = state.copyWith(
        currentIndex: nextIndex,
        selectedAnswer: null,
      );
    }
  }
}

/// Riverpod provider for the quiz view model.
final quizProvider = StateNotifierProvider<QuizViewModel, QuizState>((ref) {
  return QuizViewModel(generateQuiz: sl<GenerateQuizUseCase>());
});
