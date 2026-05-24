import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/word.dart';
import '../../domain/usecases/get_vocabulary_list.dart';
import '../../domain/usecases/sync_vocabulary.dart';
import '../../../injection.dart' show sl;

/// State for the vocabulary library screen.
class LibraryState {
  final bool isLoading;
  final String? error;
  final List<Word> words;

  const LibraryState({
    this.isLoading = false,
    this.error,
    this.words = const [],
  });

  LibraryState copyWith({bool? isLoading, String? error, List<Word>? words}) {
    return LibraryState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      words: words ?? this.words,
    );
  }

  /// Total meanings across all words — used for quiz eligibility check.
  int get totalMeanings =>
      words.fold(0, (sum, w) => sum + w.meanings.length);
}

/// ViewModel for the Vocabulary Library.
class LibraryViewModel extends StateNotifier<LibraryState> {
  final GetVocabularyListUseCase _getWords;
  final SyncVocabularyUseCase _sync;

  LibraryViewModel({
    required GetVocabularyListUseCase getWords,
    required SyncVocabularyUseCase sync,
  })  : _getWords = getWords,
        _sync = sync,
        super(const LibraryState());

  /// Load all vocabulary words.
  Future<void> loadWords() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final words = await _getWords();
      state = LibraryState(words: words);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Sync with remote and reload.
  Future<void> syncAndReload() async {
    try {
      await _sync();
      await loadWords();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

/// Riverpod provider for the library view model.
final libraryProvider =
    StateNotifierProvider<LibraryViewModel, LibraryState>((ref) {
  return LibraryViewModel(
    getWords: sl<GetVocabularyListUseCase>(),
    sync: sl<SyncVocabularyUseCase>(),
  );
});
