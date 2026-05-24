import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../router/app_router.dart';
import '../../domain/entities/quiz_question.dart';
import '../providers/quiz_provider.dart';
import '../widgets/answer_option_card.dart';

/// Quiz play screen — shows questions one at a time with 4 answer options.
class QuizPlayScreen extends ConsumerStatefulWidget {
  final String mode;

  const QuizPlayScreen({super.key, required this.mode});

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mode = _parseMode(widget.mode);
      ref.read(quizProvider.notifier).startQuiz(mode);
    });
  }

  QuizMode _parseMode(String mode) {
    switch (mode) {
      case 'wordToThai':
        return QuizMode.wordToThai;
      case 'thaiToWord':
        return QuizMode.thaiToWord;
      case 'wordToDefinition':
        return QuizMode.wordToDefinition;
      case 'definitionToWord':
        return QuizMode.definitionToWord;
      default:
        return QuizMode.wordToThai;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(quizProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.go(AppRoutes.quizModeSelect),
        ),
        title: Text(
          state.isFinished
              ? 'Results'
              : 'Question ${state.currentIndex + 1}/${state.totalQuestions}',
        ),
      ),
      body: _buildBody(context, state),
    );
  }

  Widget _buildBody(BuildContext context, QuizState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 64, color: AppColors.warning),
              const SizedBox(height: 16),
              Text(
                state.error!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      );
    }

    // Finished state — show results
    if (state.isFinished) {
      return _buildResults(context, state);
    }

    // Active question
    final question = state.currentQuestion;
    if (question == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (state.currentIndex + 1) / state.totalQuestions,
              backgroundColor: AppColors.cardDark,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 32),

          // Prompt
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  _promptLabel(question.mode),
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.5),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  question.prompt,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Answer options
          ...List.generate(question.options.length, (index) {
            final option = question.options[index];
            final colors = [
              AppColors.optionA,
              AppColors.optionB,
              AppColors.optionC,
              AppColors.optionD,
            ];

            AnswerStatus status = AnswerStatus.idle;
            if (state.selectedAnswer != null) {
              if (option == question.correctAnswer) {
                status = AnswerStatus.correct;
              } else if (option == state.selectedAnswer) {
                status = AnswerStatus.wrong;
              } else {
                status = AnswerStatus.dimmed;
              }
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnswerOptionCard(
                label: String.fromCharCode(65 + index), // A, B, C, D
                text: option,
                color: colors[index],
                status: status,
                onTap: state.selectedAnswer == null
                    ? () =>
                        ref.read(quizProvider.notifier).selectAnswer(option)
                    : null,
              ),
            );
          }),

          const Spacer(),

          // Next button (shown after answering)
          if (state.selectedAnswer != null)
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: () =>
                    ref.read(quizProvider.notifier).nextQuestion(),
                child: Text(
                  state.currentIndex < state.totalQuestions - 1
                      ? AppStrings.next
                      : 'See Results',
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context, QuizState state) {
    final percentage = state.totalQuestions > 0
        ? (state.correctCount / state.totalQuestions * 100).round()
        : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Score circle
            Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: percentage >= 70
                      ? [AppColors.accent, AppColors.accentLight]
                      : percentage >= 40
                          ? [AppColors.warning, const Color(0xFFFFE88D)]
                          : [AppColors.error, const Color(0xFFFF9E9E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (percentage >= 70
                            ? AppColors.accent
                            : AppColors.warning)
                        .withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$percentage%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            Text(
              '${state.correctCount} / ${state.totalQuestions} correct',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              percentage >= 70
                  ? 'Great job! 🎉'
                  : percentage >= 40
                      ? 'Keep practicing! 💪'
                      : 'Try again! 📚',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => context.go(AppRoutes.home),
                child: const Text('Back to Home'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _promptLabel(QuizMode mode) {
    switch (mode) {
      case QuizMode.wordToThai:
        return 'What does this word mean in Thai?';
      case QuizMode.thaiToWord:
        return 'Which word matches this Thai meaning?';
      case QuizMode.wordToDefinition:
        return 'What is the definition of this word?';
      case QuizMode.definitionToWord:
        return 'Which word matches this definition?';
    }
  }
}
