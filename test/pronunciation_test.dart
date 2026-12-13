import 'package:flutter_test/flutter_test.dart';
import 'package:kokoro_tts_flutter/src/config.dart';
import 'package:kokoro_tts_flutter/src/tokenizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('curly apostrophes inside words are read like straight ones', () async {
    final tokenizer = Tokenizer();
    for (final pair in [
      ['That’s all.', "That's all."],
      ['She couldn’t go.', "She couldn't go."],
    ]) {
      expect(await tokenizer.phonemize(pair[0]),
          await tokenizer.phonemize(pair[1]),
          reason: pair[0]);
    }
    // The contraction is one word: no separate letter "t" or "s".
    final couldnt = await tokenizer.phonemize('couldn’t');
    expect(couldnt, await tokenizer.phonemize("couldn't"));
    expect(couldnt, isNot(contains('’')));
  });

  test('added pronunciations are used for names the dictionaries lack',
      () async {
    final plain = Tokenizer();
    final withTable = Tokenizer(
      config: const TokenizerConfig(
        pronunciations: {'dorothy': 'dˈɔɹəθi', 'kipps': 'kˈɪps'},
      ),
    );
    expect(await withTable.phonemize('Dorothy'), 'dˈɔɹəθi');
    expect(await withTable.phonemize('Dorothy’s hat'), startsWith('dˈɔɹəθiz'));
    expect(await withTable.phonemize('Kipps'), 'kˈɪps');
    expect(await plain.phonemize('Dorothy'), isNot('dˈɔɹəθi'));
    // A word of the dictionary keeps its pronunciation.
    expect(await withTable.phonemize('the'), await plain.phonemize('the'));
  });
}
