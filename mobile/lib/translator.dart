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
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAll(RegExp(r'\s+([،؛,:.!؟?])'), r'$1')
    .trim();

bool _isWordCharacter(String character) {
  final code = character.runes.first;
  return (code >= 0x30 && code <= 0x39) ||
      (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A) ||
      (code >= 0x00C0 && code <= 0x024F) ||
      (code >= 0x0370 && code <= 0x03FF) ||
      (code >= 0x0400 && code <= 0x052F) ||
      (code >= 0x1E00 && code <= 0x1EFF) ||
      (code >= 0x0600 && code <= 0x06FF) ||
      (code >= 0x0750 && code <= 0x077F) ||
      (code >= 0x08A0 && code <= 0x08FF) ||
      (code >= 0xFB50 && code <= 0xFDFF) ||
      (code >= 0xFE70 && code <= 0xFEFF);
}

class _DictionaryEntry {
  _DictionaryEntry(String key, this.value)
      : characters = key.runes.map(String.fromCharCode).toList();

  final List<String> characters;
  final String value;
}

List<_DictionaryEntry> _sortedEntries(Map<String, String> dictionary) {
  final entries = dictionary.entries
      .map((entry) => _DictionaryEntry(entry.key, entry.value))
      .toList();
  entries.sort((a, b) => b.characters.length.compareTo(a.characters.length));
  return entries;
}

bool _matchesAt(
  List<String> source,
  int index,
  _DictionaryEntry entry, {
  required bool caseSensitive,
}) {
  if (index > 0 && _isWordCharacter(source[index - 1])) return false;
  final end = index + entry.characters.length;
  if (end > source.length) return false;
  if (end < source.length && _isWordCharacter(source[end])) return false;

  for (var offset = 0; offset < entry.characters.length; offset++) {
    final actual = source[index + offset];
    final expected = entry.characters[offset];
    if (caseSensitive ? actual != expected : actual.toLowerCase() != expected.toLowerCase()) {
      return false;
    }
  }
  return true;
}

String _mapDictionary(
  String source,
  Map<String, String> dictionary, {
  bool caseSensitive = true,
  Map<String, String>? unknownCharacters,
}) {
  final characters = source.runes.map(String.fromCharCode).toList();
  final entries = _sortedEntries(dictionary);
  final output = StringBuffer();
  var index = 0;

  while (index < characters.length) {
    var matched = false;
    for (final entry in entries) {
      if (!_matchesAt(characters, index, entry, caseSensitive: caseSensitive)) {
        continue;
      }
      output.write(entry.value);
      index += entry.characters.length;
      matched = true;
      break;
    }
    if (matched) continue;

    final character = characters[index];
    output.write(unknownCharacters?[character] ?? character);
    index++;
  }

  return _tidy(output.toString());
}

String _translateFa(String source) => _mapDictionary(
  _normalizeFa(source),
  faToZv,
  unknownCharacters: unit,
);

String _translateEn(String source) => _mapDictionary(
  source.replaceAll('’', "'").replaceAll('‘', "'").trim(),
  enToZv,
  caseSensitive: false,
);

String _translateZv(String source) {
  final reverseEntries = <MapEntry<String, String>>[
    ...faToZv.entries.map((entry) => MapEntry(entry.value, entry.key)),
    ...legacyZvToFa.entries.map((entry) => MapEntry(entry.key, entry.value)),
  ];
  final reverse = <String, String>{
    for (final entry in reverseEntries) entry.key: entry.value,
  };
  final entries = _sortedEntries(reverse);
  final reverseUnits = {for (final entry in unit.entries) entry.value: entry.key};
  final characters = source.replaceAll('\u200c', '').runes.map(String.fromCharCode).toList();
  final output = StringBuffer();
  var index = 0;

  while (index < characters.length) {
    var matched = false;
    for (final entry in entries) {
      if (!_matchesAt(characters, index, entry, caseSensitive: false)) {
        continue;
      }
      output.write(entry.value);
      index += entry.characters.length;
      matched = true;
      break;
    }
    if (matched) continue;

    if (index + 1 < characters.length) {
      final pair = characters[index] + characters[index + 1];
      final decoded = reverseUnits[pair];
      if (decoded != null) {
        output.write(decoded);
        index += 2;
        continue;
      }
    }

    output.write(characters[index]);
    index++;
  }

  return _tidy(output.toString());
}

String _translateFaToEn(String source) {
  final actualTranslations = Map<String, String>.fromEntries(
    faToEn.entries.where((entry) => entry.key != entry.value),
  );
  return _mapDictionary(_normalizeFa(source), actualTranslations);
}
