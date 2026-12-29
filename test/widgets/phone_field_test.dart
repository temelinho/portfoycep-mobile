import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfoycep/widgets/phone_field.dart';

void main() {
  const formatter = PhoneInputFormatter();

  TextEditingValue format(String text, [int? cursor]) =>
      formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: cursor ?? text.length),
        ),
      );

  test('telefon yazılırken gruplanır', () {
    const expected = {
      '': '',
      '0532': '0532',
      '05321': '0532 1',
      '05321234567': '0532 123 45 67',
      '053212345678': '0532 123 45 67',
      '0532 123 45 67': '0532 123 45 67',
    };
    expected.forEach((typed, text) => expect(format(typed).text, text));
  });

  test('sıfırsız ve ülke kodlu numara kabul edilir', () {
    expect(format('5321234567').text, '0532 123 45 67');
    expect(format('+90 532 123 45 67').text, '0532 123 45 67');
  });

  test('ortadaki hane silinince imleç yerinde kalır', () {
    // The third digit of `0532 123 45 67` was deleted.
    final value = format('052 123 45 67', 2);
    expect(value.text, '0521 234 56 7');
    expect(value.selection.baseOffset, 2);
  });
}
