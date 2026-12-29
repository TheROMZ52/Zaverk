import 'dictionary.dart';

enum Lang { fa, en, zv }

String langLabel(Lang lang) => switch (lang) {
  Lang.fa => 'فارسی',
  Lang.en => 'English',
  Lang.zv => 'ژاورک',
};

String langCode(Lang lang) => switch (lang) {
  Lang.fa => 'FA',
  Lang.en => 'EN',
  Lang.zv => 'ŽAVËRK',
};

bool isRtl(Lang lang) => lang == Lang.fa;

String translate(String input, Lang from, Lang to) {
  if (from == to) return input;
  if (input.trim().isEmpty) return '';
  if (from == Lang.fa && to == Lang.zv) return _translateFa(input);
  if (from == Lang.en && to == Lang.zv) return _translateEn(input);
  if (from == Lang.zv && to == Lang.fa) return _translateZv(input);
  if (from == Lang.fa && to == Lang.en) return _translateFaToEn(input);
  if (from == Lang.zv && to == Lang.en) return _translateFaToEn(_translateZv(input));
  if (from == Lang.en && to == Lang.fa) return _translateZv(_translateEn(input));
  return input;
}

String _normalizeFa(String value) => value
    .replaceAll('ي', 'ی')
    .replaceAll('ى', 'ی')
    .replaceAll('ك', 'ک')
    .replaceAll('ۀ', 'ه')
    .replaceAll('ـ', '')
    .replaceAll('\u200c', '');

String _tidy(String value) => value
    .replaceAll(RegExp(r'\\s+'), ' ')
    .replaceAll(RegExp(r'\\s+([،؛,:.!؟?])'), r'$1')
    .trim();

final RegExp _letter = RegExp(r'[A-Za-z0-9\\u00C0-\\u024F\\u1E00-\\u1EFF\\u0600-\\u06FF\\u0750-\\u077F\\u08A0-\\u08FF\\uFB50-\\uFDFF\\uFE70-\\uFEFF]');

String _replaceBounded(String source, String key, String value, {bool caseSensitive = true}) {
  final escaped = RegExp.escape(key);
  final pattern = RegExp('(?<![A-Za-z0-9\\u00C0-\\u024F\\u1E00-\\u1EFF\\u0600-\\u06FF\\u0750-\\u077F\\u08A0-\\u08FF\\uFB50-\\uFDFF\\uFE70-\\uFEFF])$escaped(?![A-Za-z0-9\\u00C0-\\u024F\\u1E00-\\u1EFF\\u0600-\\u06FF\\u0750-\\u077F\\u08A0-\\u08FF\\uFB50-\\uFDFF\\uFE70-\\uFEFF])', caseSensitive: caseSensitive);
  return source.replaceAll(pattern, value);
}

String _translateFa(String source) {
  var text = _normalizeFa(source);
  final entries = faToZv.entries.toList()..sort((a, b) => b.key.length.compareTo(a.key.length));
  for (final entry in entries) {
    text = _replaceBounded(text, entry.key, entry.value);
  }
  final output = StringBuffer();
  for (final rune in text.runes) {
    final character = String.fromCharCode(rune);
    output.write(unit[character] ?? character);
  }
  return _tidy(output.toString());
}

String _translateEn(String source) {
  var text = source.replaceAll('’', "'").replaceAll('‘', "'").trim();
  final entries = enToZv.entries.toList()..sort((a, b) => b.key.length.compareTo(a.key.length));
  for (final entry in entries) {
    text = _replaceBounded(text, entry.key, entry.value, caseSensitive: false);
  }
  return _tidy(text);
}

String _translateZv(String source) {
  var text = source.replaceAll('\u200c', '');
  final reverse = <MapEntry<String, String>>[
    ...faToZv.entries.map((entry) => MapEntry(entry.value, entry.key)),
    ...legacyZvToFa.entries.map((entry) => MapEntry(entry.key, entry.value)),
  ]..sort((a, b) => b.key.length.compareTo(a.key.length));
  for (final entry in reverse) {
    text = _replaceBounded(text, entry.key, entry.value, caseSensitive: false);
  }
  final reverseUnits = {for (final entry in unit.entries) entry.value: entry.key};
  final output = StringBuffer();
  var index = 0;
  while (index < text.length) {
    if (index + 2 <= text.length) {
      final pair = text.substring(index, index + 2);
      final decoded = reverseUnits[pair];
      if (decoded != null) {
        output.write(decoded);
        index += 2;
        continue;
      }
    }
    output.write(text[index]);
    index++;
  }
  return _tidy(output.toString());
}

String _translateFaToEn(String source) {
  var text = _normalizeFa(source);
  final entries = faToEn.entries.toList()..sort((a, b) => b.key.length.compareTo(a.key.length));
  for (final entry in entries) {
    text = _replaceBounded(text, entry.key, entry.value);
  }
  return _tidy(text);
}
