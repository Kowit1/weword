/// A single fill-the-letters question.
class FillQuestion {
  /// The meaning displayed as the clue.
  final String meaningClue;

  /// The correct word.
  final String correctWord;

  /// The masked word — each element is either a visible letter or null (hidden).
  final List<String?> maskedLetters;

  const FillQuestion({
    required this.meaningClue,
    required this.correctWord,
    required this.maskedLetters,
  });
}
