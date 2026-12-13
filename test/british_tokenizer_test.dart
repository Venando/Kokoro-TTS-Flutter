import 'package:flutter_test/flutter_test.dart';
import 'package:kokoro_tts_flutter/src/config.dart';
import 'package:kokoro_tts_flutter/src/tokenizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Tokenizer american;
  late Tokenizer british;

  setUpAll(() async {
    american = Tokenizer();
    british = Tokenizer(config: const TokenizerConfig(british: true));
    await american.ensureInitialized();
    await british.ensureInitialized();
  });

  test('british tokenizer pronounces with the British dictionary', () async {
    final us = await american.phonemize('The hard car.');
    final gb = await british.phonemize('The hard car.');
    expect(gb, isNot(us));
    expect(gb, 'ðə hˈɑːd kˈɑː.'); // long vowel, no r
    expect(us, 'ðə hˈɑɹd kˈɑɹ.');
  });

  test('inflected forms missing from the dictionaries are not spelled out',
      () async {
    // "described" and "washed" are in neither American dictionary.
    expect(await american.phonemize('described'), 'dəskɹˈIbd');
    expect(await american.phonemize('washed'), 'wˈɔʃt');
    expect(await american.phonemize('makes'), 'mˌAks');
    expect(await british.phonemize('washed'), 'wˈɒʃt');
  });
}
