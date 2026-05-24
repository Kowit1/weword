/// API endpoint constants.
class ApiEndpoints {
  ApiEndpoints._();

  /// Free Dictionary API — returns English definitions, phonetics, etc.
  /// No API key required. No Thai translations (handled separately).
  static const String dictionaryBase =
      'https://api.dictionaryapi.dev/api/v2/entries/en';

  /// Build the lookup URL for a specific word.
  static String wordLookup(String word) => '$dictionaryBase/$word';
}
