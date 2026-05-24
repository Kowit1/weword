import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../router/app_router.dart';

/// Quiz mode selection screen — user picks one of 4 quiz modes.
class QuizModeSelectionScreen extends ConsumerWidget {
  const QuizModeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: const Text(AppStrings.quiz),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose a quiz mode',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Test your vocabulary knowledge',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.5),
                  ),
            ),
            const SizedBox(height: 32),
            _QuizModeCard(
              title: AppStrings.quizModeA,
              description: 'See the word, pick the Thai meaning',
              icon: Icons.translate_rounded,
              gradient: [AppColors.primary, AppColors.primaryLight],
              onTap: () =>
                  context.go(AppRoutes.quizPlay, extra: 'wordToThai'),
            ),
            const SizedBox(height: 16),
            _QuizModeCard(
              title: AppStrings.quizModeB,
              description: 'See the Thai meaning, pick the word',
              icon: Icons.abc_rounded,
              gradient: [AppColors.accent, AppColors.accentLight],
              onTap: () =>
                  context.go(AppRoutes.quizPlay, extra: 'thaiToWord'),
            ),
            const SizedBox(height: 16),
            _QuizModeCard(
              title: AppStrings.quizModeC,
              description: 'See the word, pick the English definition',
              icon: Icons.description_rounded,
              gradient: [AppColors.optionC, const Color(0xFFFF9E9E)],
              onTap: () =>
                  context.go(AppRoutes.quizPlay, extra: 'wordToDefinition'),
            ),
            const SizedBox(height: 16),
            _QuizModeCard(
              title: AppStrings.quizModeD,
              description: 'See the definition, pick the word',
              icon: Icons.lightbulb_rounded,
              gradient: [AppColors.optionD, const Color(0xFFFFE88D)],
              onTap: () =>
                  context.go(AppRoutes.quizPlay, extra: 'definitionToWord'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizModeCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _QuizModeCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
