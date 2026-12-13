/// Numbers written with digits, as words: "1,000", "19th", "1839", "$5", "6d".
///
/// The tokenizer cuts a text at every character that is not a letter or digit,
/// so "1,000" would be read "one, zero" and "19th" could not be read at all.
/// [normalizeNumbers] rewrites them before the text is split into words.
library;

const List<String> _ones = [
  'zero',
  'one',
  'two',
  'three',
  'four',
  'five',
  'six',
  'seven',
  'eight',
  'nine',
  'ten',
  'eleven',
  'twelve',
  'thirteen',
  'fourteen',
  'fifteen',
  'sixteen',
  'seventeen',
  'eighteen',
  'nineteen',
];
const List<String> _tens = [
  '',
  '',
  'twenty',
  'thirty',
  'forty',
  'fifty',
  'sixty',
  'seventy',
  'eighty',
  'ninety',
];
const List<(int, String)> _scales = [
  (1000000000000, 'trillion'),
  (1000000000, 'billion'),
  (1000000, 'million'),
  (1000, 'thousand'),
];

/// 1839 -> "one thousand eight hundred thirty nine".
String cardinal(int n) {
  if (n < 0) return 'minus ${cardinal(-n)}';
  if (n < 20) return _ones[n];
  if (n < 100) {
    final rest = n % 10;
    return rest == 0 ? _tens[n ~/ 10] : '${_tens[n ~/ 10]} ${_ones[rest]}';
  }
  if (n < 1000) {
    final rest = n % 100;
    final head = '${_ones[n ~/ 100]} hundred';
    return rest == 0 ? head : '$head ${cardinal(rest)}';
  }
  for (final (size, name) in _scales) {
    if (n >= size) {
      final rest = n % size;
      final head = '${cardinal(n ~/ size)} $name';
      return rest == 0 ? head : '$head ${cardinal(rest)}';
    }
  }
  return n.toString(); // beyond a trillion: not a number anybody dictates
}

const Map<String, String> _ordinalOf = {
  'one': 'first',
  'two': 'second',
  'three': 'third',
  'five': 'fifth',
  'eight': 'eighth',
  'nine': 'ninth',
  'twelve': 'twelfth',
};

/// 19 -> "nineteenth", 21 -> "twenty first", 100 -> "one hundredth".
String ordinal(int n) {
  final words = cardinal(n).split(' ');
  final last = words.removeLast();
  words.add(
    _ordinalOf[last] ??
        (last.endsWith('y')
            ? '${last.substring(0, last.length - 1)}ieth'
            : '${last}th'),
  );
  return words.join(' ');
}

/// A year as it is said: 1839 -> "eighteen thirty nine", 1905 -> "nineteen oh
/// five", 1900 -> "nineteen hundred", 2000 -> "two thousand", 2020 -> "twenty
/// twenty". Only for 1100-2099.
String yearWords(int year) {
  if (year == 2000) return 'two thousand';
  if (year > 2000 && year < 2010) return 'two thousand ${_ones[year - 2000]}';
  final high = year ~/ 100;
  final low = year % 100;
  if (low == 0) return '${cardinal(high)} hundred';
  if (low < 10) return '${cardinal(high)} oh ${_ones[low]}';
  return '${cardinal(high)} ${cardinal(low)}';
}

String _plural(String words) {
  final parts = words.split(' ');
  final last = parts.removeLast();
  parts.add(last.endsWith('y')
      ? '${last.substring(0, last.length - 1)}ies'
      : '${last}s');
  return parts.join(' ');
}

String _digitsSpoken(String digits) =>
    [for (final c in digits.split('')) _ones[int.parse(c)]].join(' ');

String _amount(int n, String one, String many) => n == 1 ? one : many;

const Map<String, String> _bookSizes = {
  '8vo': 'octavo',
  '4to': 'quarto',
  '12mo': 'duodecimo',
  '16mo': 'sextodecimo',
  '18mo': 'octodecimo',
};

final RegExp _currency =
    RegExp(r'([$£€])\s?(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d{1,2}))?(?![\d])');
final RegExp _percent = RegExp(r'(?<![\d.])(\d+(?:\.\d+)?)\s?%');
final RegExp _bookSize =
    RegExp(r'\b(8vo|4to|12mo|16mo|18mo)\b', caseSensitive: false);
final RegExp _money = RegExp(r'\b(\d{1,3})(s|d)(?=[.,;:)\s]|$)');
final RegExp _decade = RegExp(r'\b(1[1-9]\d0|20[0-9]0)s\b');
final RegExp _ordinalNumber =
    RegExp(r'\b(\d+)(st|nd|rd|th)\b', caseSensitive: false);
final RegExp _thousands = RegExp(r'(?<![\d,.])\d{1,3}(?:,\d{3})+(?!\d|,\d)');
final RegExp _decimal = RegExp(r'(?<![\d.,])(\d+)\.(\d+)(?!\d|\.\d)');
final RegExp _year = RegExp(r'(?<![\d,.])(1[1-9]\d\d|20\d\d)(?!\d|,\d|\.\d)');
final RegExp _digitsAndLetters = RegExp(r'\b(\d+)([A-Za-z]+)\b');

/// A whole number from its digits; `null` if it is too long to be a number
/// anybody says (an identifier, a long string of digits).
int? _parse(String digits) => digits.length > 15 ? null : int.tryParse(digits);

/// Rewrites the numbers of [text] as words: currency ($5, £2.50), percentages,
/// shillings and pence (2s, 6d), book sizes (8vo), decades (the 1850s),
/// ordinals (19th), numbers with thousands separators (1,000), decimals (3.5),
/// years (1839) and digits stuck to letters (2H). Plain whole numbers are left
/// for the speech engine, and so is anything too long to be a number.
String normalizeNumbers(String text) {
  if (!text.contains(RegExp(r'\d'))) return text;

  text = text.replaceAllMapped(_currency, (m) {
    final amount = _parse(m[2]!.replaceAll(',', ''));
    if (amount == null) return m[0]!;
    final (whole, wholes, small, smalls) = switch (m[1]) {
      r'$' => ('dollar', 'dollars', 'cent', 'cents'),
      '£' => ('pound', 'pounds', 'penny', 'pence'),
      _ => ('euro', 'euros', 'cent', 'cents'),
    };
    var words = '${cardinal(amount)} ${_amount(amount, whole, wholes)}';
    if (m[3] != null) {
      final cents = int.parse(m[3]!.padRight(2, '0'));
      if (cents > 0) {
        words += ' and ${cardinal(cents)} ${_amount(cents, small, smalls)}';
      }
    }
    return words;
  });
  text = text.replaceAllMapped(_percent, (m) {
    final value = m[1]!;
    if (value.contains('.')) {
      final words = _decimalWords(value);
      return words == null ? m[0]! : '$words percent';
    }
    final n = _parse(value);
    return n == null ? m[0]! : '${cardinal(n)} percent';
  });
  text = text.replaceAllMapped(
    _bookSize,
    (m) => _bookSizes[m[1]!.toLowerCase()]!,
  );
  text = text.replaceAllMapped(_money, (m) {
    final n = int.parse(m[1]!); // at most three digits
    return m[2] == 's'
        ? '${cardinal(n)} ${_amount(n, 'shilling', 'shillings')}'
        : '${cardinal(n)} ${_amount(n, 'penny', 'pence')}';
  });
  text = text.replaceAllMapped(
    _decade,
    (m) => _plural(yearWords(int.parse(m[1]!))), // four digits
  );
  text = text.replaceAllMapped(_ordinalNumber, (m) {
    final n = _parse(m[1]!);
    return n == null ? m[0]! : ordinal(n);
  });
  text = text.replaceAllMapped(_thousands, (m) {
    final n = _parse(m[0]!.replaceAll(',', ''));
    return n == null ? m[0]! : cardinal(n);
  });
  text = text.replaceAllMapped(
    _decimal,
    (m) => _decimalWords('${m[1]}.${m[2]}') ?? m[0]!,
  );
  text = text.replaceAllMapped(
    _year,
    (m) => yearWords(int.parse(m[1]!)), // four digits
  );
  text = text.replaceAllMapped(_digitsAndLetters, (m) {
    final n = _parse(m[1]!);
    return n == null ? m[0]! : '${cardinal(n)} ${m[2]}';
  });
  return text;
}

String? _decimalWords(String value) {
  final parts = value.split('.');
  final whole = _parse(parts[0]);
  return whole == null
      ? null
      : '${cardinal(whole)} point ${_digitsSpoken(parts[1])}';
}
