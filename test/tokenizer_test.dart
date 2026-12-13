import 'package:flutter_test/flutter_test.dart';
import 'package:kokoro_tts_flutter/src/tokenizer.dart';
import 'dart:developer' as developer;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized(); // Required for rootBundle

  // Mock for path_provider since it's used by Tokenizer's asset loading
  // but not directly relevant to phonemization logic itself for these tests.
  // We ensure assets are bundled by setting them up in pubspec.yaml and
  // the ensureInitialized in Tokenizer will handle loading them.

  late Tokenizer tokenizer;

  setUpAll(() async {
    // This is necessary to load assets from the 'assets' folder in tests.
    // Normal assets are typically available via `rootBundle` directly,
    // but packages sometimes need explicit path resolution help in tests.
    // However, `Tokenizer.ensureInitialized()` should handle this by using
    // `rootBundle` for its assets (lexicon.json, tokenizer_vocab.json)

    // For tests, we need to make sure the rootBundle knows where to find the assets.
    // The assets are specified in pubspec.yaml of the kokoro_tts_flutter package.
    // The test environment should pick them up.

    tokenizer = Tokenizer();
    await tokenizer.ensureInitialized();
    developer.log('Tokenizer initialized for tests.', name: 'tokenizer_test');
  });

  group('Tokenizer Phonemization Tests', () {
    // Helper function to run a phonemization test
    Future<void> testPhonemization(String input, String expectedOutput,
        {String lang = 'en-us'}) async {
      final result = await tokenizer.phonemize(input, lang: lang);
      developer.log(
          'Input: "$input" -> Phonemized: "$result" (Expected: "$expectedOutput")',
          name: 'tokenizer_test');
      expect(result, expectedOutput);
    }

    test('Simple English phrase', () async {
      await testPhonemization('Hello world.', 'həlˈO wˈɜɹld.');
    });

    test('Punctuation and whitespace preservation', () async {
      // Assuming G2P handles space after comma correctly, and preserves multiple spaces if advancedSplit does.
      await testPhonemization('Hello,  world!', 'həlˈO,  wˈɜɹld!');
    });

    test('Lexicon entry: "developer"', () async {
      // "developer" is an entry of assets/lexicon.json.
      await testPhonemization(
          'Our developer is skilled.', 'ˌWəɹ dəvˈɛləpəɹ ɪz skˈɪld.');
    });

    test(
        'OOV word: "Supercalifragilisticexpialidocious" - G2P attempts phonemization',
        () async {
      // With the current malsami G2P, it attempts to phonemize this rather than returning '❓'.
      // So, our spell-out fallback is NOT triggered. This test now verifies malsami's direct output for it.
      // If malsami (Python) returns '❓' for this, then this test case highlights a difference.
      await testPhonemization('Supercalifragilisticexpialidocious',
          'sˌupəɹkˌæləfɹˌæʤəlˌɪstɪkˌɛkspiˌælədˈOʃəs');
    });

    test('OOV word: "Xyzzyq" - uses the rule-based fallback', () async {
      // A made-up word: the G2P returns '❓' and the letter rules are used.
      await testPhonemization('Xyzzyq', 'ksjzzjk');
    });

    test('Mixed known and OOV: "Hello, Fluttershy."', () async {
      // "Hello," comes from the G2P, "Fluttershy" from assets/lexicon.json.
      await testPhonemization('Hello, Fluttershy.', 'həlˈO, ˈflʌɾɚʃaɪ.');
    });

    test('Sentence with various names (entries of assets/lexicon.json)',
        () async {
      const inputText =
          'Say hi to Wang, Li, Zhang, and Zhao. Also Tanaka, Yamada, and Nakamura. And Kim, Lee, Yoon, Jung, and Park. Plus Nguyen, Tran, and Le.';
      // Names such as Wang, Zhang and Park are entries of assets/lexicon.json;
      // the other words come from the G2P.
      const expectedSpellOutText = 'sˈA hˈaɪ tu wɑŋ, liː, dʒɑŋ, ænd dʒaʊ. '
          'ˈɔlsO tɑnɑkɑ, jɑmɑdɑ, ænd nɑkɑmʊɹɑ. '
          'ænd kɪm, liː, jˈun, dʒʌŋ, ænd pɑɹk. '
          'plˈʌs ŋʌjɛn, tɹˈæn, ænd lɛ.';
      await testPhonemization(inputText, expectedSpellOutText);
    });

    group('Rule-based Fallback Tests:', () {
      test('OOV word with "sh": "Shxyz"', () async {
        // sh -> ʃ, x -> ˈɛks, y -> wˈaɪ, z -> zˈiː
        await testPhonemization('Shxyz', 'ʃksjz');
      });

      test('OOV word with "ch": "Chxyz"', () async {
        // ch -> tʃ, x -> ˈɛks, y -> wˈaɪ, z -> zˈiː
        await testPhonemization('Chxyz', 'tʃksjz');
      });

      test('OOV word with "th": "Thxyz"', () async {
        // th -> θ, x -> ˈɛks, y -> wˈaɪ, z -> zˈiː
        await testPhonemization('Thxyz', 'θksjz');
      });

      test('OOV word with "ph": "Phxyz"', () async {
        // ph -> f, x -> ˈɛks, y -> wˈaɪ, z -> zˈiː
        await testPhonemization('Phxyz', 'fksjz');
      });

      test('OOV word with no special digraphs: "Xyzab"', () async {
        // X -> ˈɛks, Y -> wˈaɪ, Z -> zˈiː, a -> ˈeɪ, b -> bˈiː
        await testPhonemization('Xyzab', 'ksjzæb');
      });
    });

    // Add more test cases here based on Python malsami outputs
    // e.g., testPhonemization('Another test case', 'Expected phonemes from Python');
  });
}
