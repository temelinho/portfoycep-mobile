import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/formatters.dart';
import '../core/utils/validators.dart';

/// Phone number, shown as `0532 123 45 67`. Read the stored form with
/// [Formatters.digitsOf].
class PhoneField extends StatelessWidget {
  /// Mobile phone of a person.
  const PhoneField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
  }) : _validator = Validators.personPhone,
       _hint = '05';

  /// Also accepts landlines.
  const PhoneField.office({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
  }) : _validator = Validators.officePhone,
       _hint = '0';

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final FormFieldValidator<String> _validator;
  final String _hint;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: _validator,
      keyboardType: TextInputType.phone,
      inputFormatters: const [PhoneInputFormatter()],
      autofillHints: const [AutofillHints.telephoneNumber],
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: 'Telefon',
        prefixIcon: const Icon(Icons.phone_outlined),
        hintText: _hint,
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
