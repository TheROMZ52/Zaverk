import 'package:flutter_test/flutter_test.dart';
import '../lib/translator.dart';

void main() {
  group('Žavërk website translation parity', () {
    test('translates the website sample words', () {
      expect(translate('سلام', Lang.fa, Lang.zv), 'Šævra');
      expect(translate('بازی', Lang.fa, Lang.zv), 'VæƵ');
    });

    test('translates the website sample phrase', () {
      expect(translate('سلام دوست من', Lang.fa, Lang.zv), 'Šævra Drøk Në');
    });

    test('translates English phrases with case-insensitive matching', () {
      expect(translate('I love you.', Lang.en, Lang.zv), 'Në Vü Drøklæv.');
    });

    test('decodes known Žavërk words', () {
      expect(translate('Šævra Drøk Në', Lang.zv, Lang.fa), 'سلام دوست من');
    });

    test('uses character fallback for unknown Persian words', () {
      expect(translate('سلامی', Lang.fa, Lang.zv), 'ʂøłøžäмäÿä');
    });

    test('does not replace dictionary entries inside larger words', () {
      expect(translate('friendship', Lang.en, Lang.zv), 'friendship');
    });

    test('keeps unsupported Persian words instead of pretending they were translated', () {
      expect(translate('گجت', Lang.fa, Lang.en), 'گجت');
    });

    test('uses real local Persian-English dictionary entries', () {
      expect(translate('سلام دوست من', Lang.fa, Lang.en), 'hello my friend');
    });

    test('keeps punctuation attached to translated text', () {
      expect(translate('سلام!', Lang.fa, Lang.zv), 'Šævra!');
    });
  });
}
