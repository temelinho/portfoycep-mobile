import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/formatters.dart';
import '../core/utils/validators.dart';

/// Mobile phone of a person, shown as `0532 123 45 67`. Read the stored form
/// with [Formatters.digitsOf].
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: Validators.personPhone,
      keyboardType: TextInputType.phone,
      inputFormatters: const [PhoneInputFormatter()],
      autofillHints: const [AutofillHints.telephoneNumber],
      textInputAction: textInputAction,
      decoration: const InputDecoration(
        labelText: 'Telefon',
        hintText: '05',
        errorMaxLines: 3,
      ),
    );
  }
}

/// Groups the digits while typing. Also accepts `532...` and `+90 532...`.
class PhoneInputFormatter extends TextInputFormatter {
  const PhoneInputFormatter();

  static const _length = 11;
  static const _groupEnds = {4, 7, 9};

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = newValue.selection.end;
    var digits = Formatters.digitsOf(newValue.text);
    var digitsBeforeCursor = cursor < 0
        ? digits.length
        : Formatters.digitsOf(newValue.text.substring(0, cursor)).length;

    if (digits.length == 12 && digits.startsWith('90')) {
      digits = digits.substring(1);
      digitsBeforeCursor -= 1;
    } else if (digits.startsWith('5')) {
      digits = '0$digits';
      digitsBeforeCursor += 1;
    }
    if (digits.length > _length) digits = digits.substring(0, _length);

    final text = StringBuffer();
    var offset = 0;
    for (var i = 0; i < digits.length; i++) {
      if (_groupEnds.contains(i)) text.write(' ');
      text.write(digits[i]);
      if (i + 1 == digitsBeforeCursor) offset = text.length;
    }
    return TextEditingValue(
      text: '$text',
      selection: TextSelection.collapsed(
        offset: digitsBeforeCursor >= digits.length ? text.length : offset,
      ),
    );
  }
}
