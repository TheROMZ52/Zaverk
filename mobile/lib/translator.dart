import 'dictionary.dart';

enum Lang { fa, en, zv }

String langLabel(Lang l) {
  switch (l) {
    case Lang.fa: return 'فارسی';
    case Lang.en: return 'English';
    case Lang.zv: return 'Žavërk';
  }
}

String translate(String input, Lang from, Lang to) {
  if (from == to) return input;
  final text = input.trim();
  if (text.isEmpty) return '';

  if (from == Lang.fa && to == Lang.zv) return _mapWords(text, faToZv);
  if (from == Lang.zv && to == Lang.fa) return _mapWords(text, zvToFa);
  if (from == Lang.en && to == Lang.zv) return _mapWords(text, enToZv, lowerKeys: true);
  if (from == Lang.zv && to == Lang.en) return _mapWords(text, zvToEn);
  if (from == Lang.fa && to == Lang.en) {
    return _mapWords(_mapWords(text, faToZv), zvToEn);
  }
  if (from == Lang.en && to == Lang.fa) {
    return _mapWords(_mapWords(text, enToZv, lowerKeys: true), zvToFa);
  }
  return input;
}

String _mapWords(String text, Map<String, String> dict, {bool lowerKeys = false}) {
  final keys = dict.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
  String result = text;
  for (final key in keys) {
    final pattern = RegExp(RegExp.escape(key), caseSensitive: !lowerKeys);
    result = result.replaceAllMapped(pattern, (m) {
      return dict[lowerKeys ? key.toLowerCase() : key] ?? m.group(0)!;
    });
  }
  return result;
}
