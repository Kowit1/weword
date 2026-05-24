import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../vocabulary/domain/entities/meaning.dart';
import '../../domain/usecases/lookup_word.dart';
import '../../domain/usecases/save_selected_meanings.dart';
import '../../../injection.dart' show sl;

/// State for the "Add Word" flow.
class AddWordState {
  final bool isSearching;
  final String? searchError;
  final String searchedWord;
  final List<Meaning> availableMeanings;
  final Set<String> selectedMeaningIds;
  final bool isSaving;
  final bool savedSuccessfully;

  const AddWordState({
    this.isSearching = false,
    this.searchError,
    this.searchedWord = '',
    this.availableMeanings = const [],
    this.selectedMeaningIds = const {},
    this.isSaving = false,
    this.savedSuccessfully = false,
  });

  AddWordState copyWith({
    bool? isSearching,
    String? searchError,
    String? searchedWord,
    List<Meaning>? availableMeanings,
    Set<String>? selectedMeaningIds,
    bool? isSaving,
    bool? savedSuccessfully,
  }) {
    return AddWordState(
      isSearching: isSearching ?? this.isSearching,
      searchError: searchError,
      searchedWord: searchedWord ?? this.searchedWord,
      availableMeanings: availableMeanings ?? this.availableMeanings,
      selectedMeaningIds: selectedMeaningIds ?? this.selectedMeaningIds,
      isSaving: isSaving ?? this.isSaving,
      savedSuccessfully: savedSuccessfully ?? this.savedSuccessfully,
    );
  }
}

/// ViewModel for the Add Word screen.
class AddWordViewModel extends StateNotifier<AddWordState> {
  final LookupWordUseCase _lookupWord;
  final SaveSelectedMeaningsUseCase _saveMeanings;

  AddWordViewModel({
    required LookupWordUseCase lookupWord,
    required SaveSelectedMeaningsUseCase saveMeanings,
  })  : _lookupWord = lookupWord,
        _saveMeanings = saveMeanings,
        super(const AddWordState());

  /// Search for a word in the dictionary API.
  Future<void> searchWord(String word) async {
    if (word.trim().isEmpty) return;

    state = AddWordState(
      isSearching: true,
      searchedWord: word.trim().toLowerCase(),
    );

    try {
      final meanings = await _lookupWord(word.trim().toLowerCase());
      state = state.copyWith(
        isSearching: false,
        availableMeanings: meanings,
      );
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        searchError: e.toString(),
      );
    }
  }

  /// Toggle a meaning selection.
  void toggleMeaning(String meaningId) {
    final current = Set<String>.from(state.selectedMeaningIds);
    if (current.contains(meaningId)) {
      current.remove(meaningId);
    } else {
      current.add(meaningId);
    }
    state = state.copyWith(selectedMeaningIds: current);
  }

  /// Update the Thai meaning for a specific meaning (user-provided).
  void updateThaiMeaning(String meaningId, String thaiMeaning) {
    final updated = state.availableMeanings.map((m) {
      if (m.id == meaningId) {
        return Meaning(
          id: m.id,
          thaiMeaning: thaiMeaning,
          englishDefinition: m.englishDefinition,
          partOfSpeech: m.partOfSpeech,
        );
      }
      return m;
    }).toList();

    state = state.copyWith(availableMeanings: updated);
  }

  /// Save only the selected meanings.
  Future<void> saveSelectedMeanings() async {
    if (state.selectedMeaningIds.isEmpty) return;

    state = state.copyWith(isSaving: true);

    try {
      final selected = state.availableMeanings
          .where((m) => state.selectedMeaningIds.contains(m.id))
          .toList();

      await _saveMeanings(
        word: state.searchedWord,
        selectedMeanings: selected,
      );

      state = state.copyWith(isSaving: false, savedSuccessfully: true);
    } catch (e) {
      state = state.copyWith(isSaving: false, searchError: e.toString());
    }
  }

  /// Reset state for a new search.
  void reset() {
    state = const AddWordState();
  }
}

/// Riverpod provider for the Add Word view model.
final addWordProvider =
    StateNotifierProvider<AddWordViewModel, AddWordState>((ref) {
  return AddWordViewModel(
    lookupWord: sl<LookupWordUseCase>(),
    saveMeanings: sl<SaveSelectedMeaningsUseCase>(),
  );
});
