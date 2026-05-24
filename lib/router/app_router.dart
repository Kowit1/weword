import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/vocabulary/presentation/screens/home_screen.dart';
import '../features/vocabulary/presentation/screens/add_word_screen.dart';
import '../features/vocabulary/presentation/screens/library_screen.dart';
import '../features/quiz/presentation/screens/quiz_mode_selection_screen.dart';
import '../features/quiz/presentation/screens/quiz_play_screen.dart';
import '../features/fill_letters/presentation/screens/fill_difficulty_screen.dart';
import '../features/fill_letters/presentation/screens/fill_play_screen.dart';

/// Route path constants.
class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String addWord = '/add-word';
  static const String library = '/library';
  static const String quizModeSelect = '/quiz';
  static const String quizPlay = '/quiz/play';
  static const String fillDifficulty = '/fill-letters';
  static const String fillPlay = '/fill-letters/play';
}

/// Build the GoRouter configuration with auth-based redirects.
GoRouter buildRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isAuthenticated = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;

      // Not authenticated → redirect to login.
      if (!isAuthenticated && !isAuthRoute) return AppRoutes.login;

      // Authenticated but on auth route → redirect to home.
      if (isAuthenticated && isAuthRoute) return AppRoutes.home;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.addWord,
        builder: (context, state) => const AddWordScreen(),
      ),
      GoRoute(
        path: AppRoutes.library,
        builder: (context, state) => const LibraryScreen(),
      ),
      GoRoute(
        path: AppRoutes.quizModeSelect,
        builder: (context, state) => const QuizModeSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.quizPlay,
        builder: (context, state) {
          final mode = state.extra as String? ?? 'wordToThai';
          return QuizPlayScreen(mode: mode);
        },
      ),
      GoRoute(
        path: AppRoutes.fillDifficulty,
        builder: (context, state) => const FillDifficultyScreen(),
      ),
      GoRoute(
        path: AppRoutes.fillPlay,
        builder: (context, state) {
          final difficulty = state.extra as String? ?? 'medium';
          return FillPlayScreen(difficulty: difficulty);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'Page not found',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),
    ),
  );
}
