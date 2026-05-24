import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../router/app_router.dart';
import '../providers/add_word_provider.dart';
import '../widgets/meaning_card.dart';

/// Add Word screen — search for a word, view meanings, select and save.
class AddWordScreen extends ConsumerStatefulWidget {
  const AddWordScreen({super.key});

  @override
  ConsumerState<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends ConsumerState<AddWordScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Reset state when entering the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(addWordProvider.notifier).reset();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addWordProvider);

    // Navigate back to library on successful save.
    ref.listen<AddWordState>(addWordProvider, (prev, next) {
      if (next.savedSuccessfully) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Word saved successfully! 🎉'),
            backgroundColor: AppColors.success,
          ),
        );
        context.go(AppRoutes.library);
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.go(AppRoutes.home),
        ),
        title: const Text(AppStrings.addWord),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: AppStrings.searchWord,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                ref.read(addWordProvider.notifier).reset();
                              },
                            )
                          : null,
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (value) => _search(value),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: state.isSearching
                        ? null
                        : () => _search(_searchController.text),
                    child: state.isSearching
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search_rounded),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Results
          Expanded(
            child: _buildContent(context, state),
          ),
        ],
      ),

      // Save FAB — shown only when meanings are selected
      floatingActionButton: state.selectedMeaningIds.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: state.isSaving
                  ? null
                  : () =>
                      ref.read(addWordProvider.notifier).saveSelectedMeanings(),
              backgroundColor: AppColors.accent,
              icon: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded, color: Colors.white),
              label: Text(
                '${AppStrings.saveMeanings} (${state.selectedMeaningIds.length})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildContent(BuildContext context, AddWordState state) {
    // Error state
    if (state.searchError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppColors.textSecondaryDark,
            ),
            const SizedBox(height: 16),
            Text(
              state.searchError!,
              style: const TextStyle(color: AppColors.textSecondaryDark),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Empty initial state
    if (state.availableMeanings.isEmpty && !state.isSearching) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.manage_search_rounded,
              size: 80,
              color: AppColors.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Type a word to look up its meanings',
              style: TextStyle(
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.5),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    // Meanings list
    if (state.availableMeanings.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    state.searchedWord,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${state.availableMeanings.length} meanings found',
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.color
                        ?.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              AppStrings.selectMeanings,
              style: TextStyle(
                color: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.color
                    ?.withOpacity(0.6),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
              itemCount: state.availableMeanings.length,
              itemBuilder: (context, index) {
                final meaning = state.availableMeanings[index];
                final isSelected =
                    state.selectedMeaningIds.contains(meaning.id);

                return MeaningCard(
                  meaning: meaning,
                  isSelected: isSelected,
                  onToggle: () => ref
                      .read(addWordProvider.notifier)
                      .toggleMeaning(meaning.id),
                  onThaiMeaningChanged: (value) => ref
                      .read(addWordProvider.notifier)
                      .updateThaiMeaning(meaning.id, value),
                  showThaiInput: true,
                );
              },
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  void _search(String word) {
    if (word.trim().isEmpty) return;
    ref.read(addWordProvider.notifier).searchWord(word);
  }
}
