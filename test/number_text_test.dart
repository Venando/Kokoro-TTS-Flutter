import 'package:flutter_test/flutter_test.dart';
import 'package:kokoro_tts_flutter/src/number_text.dart';

void main() {
  test('cardinal numbers', () {
    expect(cardinal(0), 'zero');
    expect(cardinal(13), 'thirteen');
    expect(cardinal(42), 'forty two');
    expect(cardinal(100), 'one hundred');
    expect(cardinal(1839), 'one thousand eight hundred thirty nine');
    expect(cardinal(1000000), 'one million');
  });

  test('ordinal numbers', () {
    expect(ordinal(1), 'first');
    expect(ordinal(2), 'second');
    expect(ordinal(3), 'third');
    expect(ordinal(4), 'fourth');
    expect(ordinal(12), 'twelfth');
    expect(ordinal(19), 'nineteenth');
    expect(ordinal(20), 'twentieth');
    expect(ordinal(21), 'twenty first');
    expect(ordinal(100), 'one hundredth');
    expect(ordinal(101), 'one hundred first');
    expect(ordinal(1000), 'one thousandth');
  });

  test('years', () {
    expect(yearWords(1839), 'eighteen thirty nine');
    expect(yearWords(1905), 'nineteen oh five');
    expect(yearWords(1900), 'nineteen hundred');
    expect(yearWords(1100), 'eleven hundred');
    expect(yearWords(2000), 'two thousand');
    expect(yearWords(2005), 'two thousand five');
    expect(yearWords(2020), 'twenty twenty');
  });

  test('numbers inside a text', () {
    expect(normalizeNumbers('In 1839, he left.'),
        'In eighteen thirty nine, he left.');
    expect(normalizeNumbers('the 19th century'), 'the nineteenth century');
    expect(normalizeNumbers('the 1st and 22nd'), 'the first and twenty second');
    expect(normalizeNumbers('the 1850s'), 'the eighteen fifties');
    expect(normalizeNumbers('the 1900s'), 'the nineteen hundreds');
    expect(normalizeNumbers('1,000 men and 12,345 horses'),
        'one thousand men and twelve thousand three hundred forty five horses');
    expect(normalizeNumbers('pi is 3.14'), 'pi is three point one four');
    expect(normalizeNumbers(r'It cost $5, then $5.50 and £1.'),
        'It cost five dollars, then five dollars and fifty cents and one pound.');
    expect(normalizeNumbers('10% of 2.5%'),
        'ten percent of two point five percent');
    expect(normalizeNumbers('It cost 6d. and 1s. 2d.'),
        'It cost six pence. and one shilling. two pence.');
    expect(
        normalizeNumbers('an 8vo volume, a 4to'), 'an octavo volume, a quarto');
    expect(normalizeNumbers('the 2H atoms'), 'the two H atoms');
  });

  test('other numbers are left alone', () {
    for (final text in [
      'No digits here.',
      'Chapter 5. Then 12 men.',
      'John 3:16',
      'the list 1,2,3',
      'section 2.1.3',
      'a 4-year-old',
    ]) {
      expect(normalizeNumbers(text), text, reason: text);
    }
  });

  test('digit strings too long for a number do not break the text', () {
    final long = '1' * 40;
    for (final text in [
      long,
      '${long}th',
      '$long%',
      '\$$long',
      '$long.5',
      '${long}H',
      'id ${long.substring(0, 3)},${long.substring(0, 3)},${long.substring(0, 3)},${long.substring(0, 3)}x',
    ]) {
      expect(normalizeNumbers(text), isA<String>(), reason: text);
    }
    expect(normalizeNumbers('${long}th'), '${long}th');
  });
}
