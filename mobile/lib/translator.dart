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

const _wordBoundary = r'A-Za-z0-9\u00C0-\u024F\u0370-\u03FF\u0400-\u052F\u1E00-\u1EFF\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF';

class _ProtectedText {
  const _ProtectedText(this.text, this.values);
  final String text;
  final List<String> values;
}

const _slotStart = '\uE000';
const _slotEnd = '\uE001';
final _slotPattern = '${RegExp.escape(_slotStart)}\\d+${RegExp.escape(_slotEnd)}';

_ProtectedText _protect(
  String source,
  List<MapEntry<String, String>> entries, {
  bool caseSensitive = false,
}) {
  var text = source;
  final values = <String>[];
  for (final entry in entries) {
    if (entry.key.isEmpty) continue;
    final pattern = RegExp(
      '(^|[^' + _wordBoundary + '])' +
      RegExp.escape(entry.key) +
      r'(?=$|[^' + _wordBoundary + '])',
      caseSensitive: caseSensitive,
    );
    text = text.replaceAllMapped(pattern, (match) {
      final index = values.length;
      values.add(entry.value);
      return '${match.group(1) ?? ''}$_slotStart$index$_slotEnd';
    });
  }
  return _ProtectedText(text, values);
}

String _restore(String source, List<String> values) =>
    source.replaceAllMapped(
      RegExp('${RegExp.escape(_slotStart)}(\\d+)${RegExp.escape(_slotEnd)}'),
      (match) {
        final index = int.parse(match.group(1)!);
        return index < values.length ? values[index] : '';
      },
    );

List<String> _chunks(String source) =>
    source.split(RegExp('($_slotPattern|\\s+)'));

bool _isProtectedOrWhitespace(String value) =>
    value.contains(_slotStart) || value.trim().isEmpty;

String _transliterate(String source) {
  final output = StringBuffer();
  for (final rune in source.runes) {
    final character = String.fromCharCode(rune);
    output.write(unit[character] ?? character);
  }
  return output.toString();
}

String _translateFa(String source) {
  final entries = faToZv.entries.toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  final protected = _protect(_normalizeFa(source), entries);
  final converted = _chunks(protected.text).map((chunk) {
    if (_isProtectedOrWhitespace(chunk)) return chunk;
    return _transliterate(chunk);
  }).join();
  return _tidy(_restore(converted, protected.values));
}

String _translateEn(String source) {
  final normalized = source.replaceAll('’', "'").replaceAll('‘', "'").trim();
  final entries = enToZv.entries.toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  final protected = _protect(normalized, entries);
  final converted = _chunks(protected.text).map((chunk) {
    if (_isProtectedOrWhitespace(chunk)) return chunk;
    return enToZv[chunk.toLowerCase()] ?? chunk;
  }).join();
  return _tidy(_restore(converted, protected.values));
}

String _decodeUnknownZv(String source, Map<String, String> reverseUnits) {
  final output = StringBuffer();
  var index = 0;
  while (index < source.length) {
    if (index + 2 <= source.length) {
      final pair = source.substring(index, index + 2);
      final decoded = reverseUnits[pair];
      if (decoded != null) {
        output.write(decoded);
        index += 2;
        continue;
      }
    }
    output.write(source[index]);
    index++;
  }
  return output.toString();
}

String _translateZv(String source) {
  final reverse = <MapEntry<String, String>>[
    ...faToZv.entries.map((entry) => MapEntry(entry.value, entry.key)),
    ...legacyZvToFa.entries.map((entry) => MapEntry(entry.key, entry.value)),
  ]..sort((a, b) => b.key.length.compareTo(a.key.length));
  final protected = _protect(source.replaceAll('\u200c', ''), reverse);
  final reverseUnits = {for (final entry in unit.entries) entry.value: entry.key};
  final decoded = _chunks(protected.text).map((chunk) {
    if (_isProtectedOrWhitespace(chunk)) return chunk;
    return _decodeUnknownZv(chunk, reverseUnits);
  }).join();
  return _tidy(_restore(decoded, protected.values));
}

String _translateFaToEn(String source) {
  final entries = faToEn.entries.toList()
    ..sort((a, b) => b.key.length.compareTo(a.key.length));
  final protected = _protect(_normalizeFa(source), entries);
  return _tidy(_restore(protected.text, protected.values));
}
