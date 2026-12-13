# Changelog

## Unreleased
- `TokenizerConfig.british` pronounces with British English; the matching
  dictionaries (`gb_gold`, `gb_silver`, or the preloaded ones) are used.
- Preloaded data: `TokenizerConfig.preloadedGold/Silver/Vocab/Lexicon` and
  `KokoroConfig.preloadedVoices` skip loading assets (for background isolates).
- `Kokoro.initialize(sessionOptions:)` passes `OrtSessionOptions` (threads,
  arena) to ONNX Runtime.
- The tokenizer keeps apostrophes inside words (`don't`).
- Uses `flutter_onnxruntime` ^1.10.0 from pub.dev (inference runs off the UI
  thread on every platform) instead of a fork, and the malsami fork with
  misaki's -s/-ed/-ing handling.
- `TokenizerConfig.pronunciations`: phonemes for words that are not in the
  dictionaries (names, rare words); `Dorothy's`, `-ed` and `-ing` forms are built
  from them.
- Fix: a typographic apostrophe inside a word (`That’s`, `couldn’t`) split the
  word and spelled out the letters ("that-ess"); it is read like `'` now.
- Removed the unused `KokoroConfig.preloadedModel` and the error-swallowing
  session fallback.

## 0.1.0
- Initial release of Kokoro TTS Flutter.
- Multi-language TTS support via ONNX Runtime.
- Includes tokenizer, phonemizer, and audio synthesis utilities.
- Example and integration tests included.

## 0.1.1
- Update Malsami library version to 0.0.2

## 0.1.2
- Update Malsami library version to 0.0.3

## 0.2.0
- Add int8 model support