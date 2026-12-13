/// Maximum phoneme length allowed
const int maxPhonemeLength = 510;

/// Sample rate for audio output
const int sampleRate = 24000;

/// Tokenizer configuration
class TokenizerConfig {
  /// Path to lexicon files (optional)
  final String? lexiconPath;

  final String? preloadedSilver;

  final String? preloadedGold;

  final String? preloadedVocab;

  final String? preloadedLexicon;

  /// Pronunciations (phonemes) of words that are not in the dictionaries, such
  /// as names, by lower-case word. They count as known words: "Dorothy's" is
  /// built from "dorothy". Dictionary entries are not replaced.
  final Map<String, String>? pronunciations;

  /// Pronounce with British English (the dictionaries gb_gold / gb_silver of
  /// malsami, or the preloaded ones) instead of American English.
  final bool british;

  const TokenizerConfig(
      {this.lexiconPath,
      this.preloadedSilver,
      this.preloadedGold,
      this.preloadedVocab,
      this.preloadedLexicon,
      this.pronunciations,
      this.british = false});
}

/// Core Kokoro configuration
class KokoroConfig {
  /// Path to the model file
  final String modelPath;

  /// Path to the voices file
  final String voicesPath;

  /// Whether the model is an int8 quantized model
  final bool isInt8;

  /// The voices JSON, when it is already loaded (for example to be passed to
  /// a background isolate); [voicesPath] is not read then.
  final String? preloadedVoices;

  /// Tokenizer configuration
  final TokenizerConfig? tokenizerConfig;

  const KokoroConfig({
    required this.modelPath,
    required this.voicesPath,
    this.isInt8 = false,
    this.tokenizerConfig,
    this.preloadedVoices,
  });

  /// Validates the configuration
  ///
  /// Note: This method no longer checks if the files exist as assets are accessed
  /// differently in Flutter and cannot be checked with File.existsSync().
  /// The actual existence will be verified when the assets are loaded.
  void validate() {
    // Just check that the paths are non-empty
    if (voicesPath.isEmpty ||
        preloadedVoices != null && preloadedVoices!.isEmpty) {
      throw ArgumentError('Voices path cannot be empty');
    }

    if (modelPath.isEmpty) {
      throw ArgumentError('Model path cannot be empty');
    }
  }

  /// Create a copy of this config with updated values
  KokoroConfig copyWith({
    String? modelPath,
    String? voicesPath,
    bool? isInt8,
    String? preloadedVoices,
    TokenizerConfig? tokenizerConfig,
  }) {
    return KokoroConfig(
      modelPath: modelPath ?? this.modelPath,
      voicesPath: voicesPath ?? this.voicesPath,
      isInt8: isInt8 ?? this.isInt8,
      tokenizerConfig: tokenizerConfig ?? this.tokenizerConfig,
      preloadedVoices: preloadedVoices ?? this.preloadedVoices,
    );
  }
}
