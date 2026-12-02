import 'package:flutter_test/flutter_test.dart';
import 'package:tailorproo/Screens/Order/NewOrder/inch_format.dart';

String type(String keys) {
  var typed = '';
  for (final key in keys.split(' ')) {
    typed = TypedNumber.press(typed, key);
  }
  return typed;
}

void main() {
  group('TypedNumber', () {
    test('types whole inches with a quarter', () {
      expect(type('3 8 ½'), '38½');
      expect(TypedNumber.toStored('38½'), '38.5');
      expect(TypedNumber.toStored('15¼'), '15.25');
      expect(TypedNumber.toStored('40¾'), '40.75');
    });

    test('a second fraction replaces the first', () {
      expect(type('3 8 ½ ¾'), '38¾');
    });

    test('ignores digits after a fraction and fractions after a dot', () {
      expect(type('3 8 ½ 2'), '38½');
      expect(type('3 8 . 5 ½'), '38.5');
    });

    test('backspace removes the last thing typed', () {
      expect(type('3 8 ½ ⌫'), '38');
      expect(type('⌫'), '');
    });

    test('a lone fraction means less than an inch', () {
      expect(TypedNumber.toStored('½'), '0.5');
    });

    test('decimals and whole numbers store plainly', () {
      expect(TypedNumber.toStored('38.5'), '38.5');
      expect(TypedNumber.toStored('38.'), '38');
      expect(TypedNumber.toStored('40'), '40');
      expect(TypedNumber.toStored(''), '');
    });

    test('money: no leading zero, 00 key, length cap', () {
      expect(type('0 5'), '5');
      expect(type('4 00'), '400');
      expect(type('1 2 3 4 5 6 7 8'), '1234567');
    });
  });

  group('InchFormat.show', () {
    test('shows quarters as fractions', () {
      expect(InchFormat.show('38.5'), '38½');
      expect(InchFormat.show('15.25'), '15¼');
      expect(InchFormat.show('40.75'), '40¾');
      expect(InchFormat.show('40'), '40');
      expect(InchFormat.show('0.5'), '½');
    });

    test('leaves other values as they are', () {
      expect(InchFormat.show('12.3'), '12.3');
      expect(InchFormat.show('abc'), 'abc');
    });
  });
}
