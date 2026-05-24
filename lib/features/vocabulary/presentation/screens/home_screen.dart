import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../router/app_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/library_provider.dart';

/// Home screen — hub for all features.
///
/// Shows a greeting and 4 feature cards: Library, Add Word, Quiz, Fill Letters.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    // Load vocabulary on entry for word count display.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(libraryProvider.notifier).loadWords();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final library = ref.watch(libraryProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar with greeting and logout
              _buildTopBar(context, auth),
              const SizedBox(height: 32),

              // Stats banner
              _buildStatsBanner(library),
              const SizedBox(height: 32),

              // Feature grid
              _buildFeatureGrid(context, library),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, AuthState auth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello! 👋',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.6),
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.appName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.logout_rounded),
          tooltip: AppStrings.logout,
          onPressed: () {
            ref.read(authProvider.notifier).signOut();
            context.go(AppRoutes.login);
          },
        ),
      ],
    );
  }

  Widget _buildStatsBanner(LibraryState library) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              label: 'Words',
              value: '${library.words.length}',
              icon: Icons.book_rounded,
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.3),
          ),
          Expanded(
            child: _StatItem(
              label: 'Meanings',
              value: '${library.totalMeanings}',
              icon: Icons.translate_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid(BuildContext context, LibraryState library) {
    final canPlayGames = library.totalMeanings >= 4;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _FeatureCard(
                title: AppStrings.myLibrary,
                subtitle: '${library.words.length} words',
                icon: Icons.collections_bookmark_rounded,
                gradient: const [Color(0xFF6C63FF), Color(0xFF9D97FF)],
                onTap: () => context.go(AppRoutes.library),
                delay: 0,
                animController: _animController,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _FeatureCard(
                title: AppStrings.addWord,
                subtitle: 'Learn new words',
                icon: Icons.add_circle_outline_rounded,
                gradient: const [Color(0xFF00D9A6), Color(0xFF5EFFD4)],
                onTap: () => context.go(AppRoutes.addWord),
                delay: 1,
                animController: _animController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _FeatureCard(
                title: AppStrings.quiz,
                subtitle: canPlayGames ? 'Test yourself' : 'Need 4+ meanings',
                icon: Icons.quiz_rounded,
                gradient: const [Color(0xFFFF6B6B), Color(0xFFFF9E9E)],
                onTap: canPlayGames
                    ? () => context.go(AppRoutes.quizModeSelect)
                    : null,
                delay: 2,
                animController: _animController,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _FeatureCard(
                title: AppStrings.fillLetters,
                subtitle: canPlayGames
                    ? 'Spell it out'
                    : 'Need 4+ meanings',
                icon: Icons.spellcheck_rounded,
                gradient: const [Color(0xFFFFD93D), Color(0xFFFFE88D)],
                onTap: library.words.isNotEmpty
                    ? () => context.go(AppRoutes.fillDifficulty)
                    : null,
                delay: 3,
                animController: _animController,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Stat item in the banner.
class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// Animated feature card with gradient background.
class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback? onTap;
  final int delay;
  final AnimationController animController;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
    required this.delay,
    required this.animController,
  });

  @override
  Widget build(BuildContext context) {
    final animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: animController,
        curve: Interval(
          0.1 * delay,
          0.4 + 0.1 * delay,
          curve: Curves.easeOut,
        ),
      ),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animation),
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 160,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: onTap != null
                    ? gradient
                    : gradient.map((c) => c.withOpacity(0.4)).toList(),
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: onTap != null
                  ? [
                      BoxShadow(
                        color: gradient.first.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: Colors.white, size: 32),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
