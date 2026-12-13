import 'package:flutter_test/flutter_test.dart';
import 'package:kokoro_tts_flutter/src/config.dart';
import 'package:kokoro_tts_flutter/src/tokenizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  _words();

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

void _words() {
  late Tokenizer tokenizer;
  setUpAll(() async {
    tokenizer = Tokenizer();
    await tokenizer.ensureInitialized();
  });

  Future<void> same(String a, String b) async {
    expect(await tokenizer.phonemize(a), await tokenizer.phonemize(b),
        reason: '$a / $b');
  }

  test('a quotation mark is not part of a word', () async {
    expect(await tokenizer.phonemize("'What"),
        "'${await tokenizer.phonemize('What')}");
    expect(await tokenizer.phonemize("it ' it"), contains("'"));
    expect(await tokenizer.phonemize("doin'"),
        "${await tokenizer.phonemize('doin')}'");
    await same("the boys' hats", "the boys' hats");
  });

  test('accented and Greek letters do not cut a word in pieces', () async {
    await same('Napoléon', 'Napoleon');
    await same('café', 'cafe');
    await same('Cæsar', 'Caesar');
    await same('naïve façade', 'naive facade');
    await same('νοῦς', 'nous');
  });

  test('chemical symbols and vowel-less abbreviations are spelled', () async {
    final letters = await tokenizer.phonemize('H C L');
    expect(await tokenizer.phonemize('HCl'), letters);
    expect(await tokenizer.phonemize('F e'), await tokenizer.phonemize('Fe'));
    expect(
        await tokenizer.phonemize('ftp'), await tokenizer.phonemize('F T P'));
    // A short word with a vowel is still read by the letter rules.
    expect(await tokenizer.phonemize('Xyzab'), 'ksjzæb');
  });

  test('numbers are read as words', () async {
    await same('in 1839', 'in eighteen thirty nine');
    await same('1,000 men', 'one thousand men');
    await same('the 19th century', 'the nineteenth century');
    await same(r'It cost $5.', 'It cost five dollars.');
    await same('6d.', 'six pence.');
  });
}
