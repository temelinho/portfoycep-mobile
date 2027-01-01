import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/utils/formatters.dart';
import '../core/utils/validators.dart';

/// Whole number that is grouped while typing, such as `4.250.000`. Read it
/// with [Formatters.numberOf].
class NumberField extends StatelessWidget {
  /// Amount in Turkish lira.
  const NumberField.money({
    super.key,
    required this.controller,
    this.label = 'Fiyat',
    this.validator = Validators.price,
    this.textInputAction = TextInputAction.next,
  }) : _unit = 'TL',
       _icon = Icons.payments_outlined;

  const NumberField.area({
    super.key,
    required this.controller,
    this.label = 'Alan',
    this.validator = Validators.area,
    this.textInputAction = TextInputAction.next,
  }) : _unit = 'm²',
       _icon = Icons.square_foot_outlined;

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String> validator;
  final TextInputAction textInputAction;
  final String _unit;
  final IconData _icon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: TextInputType.number,
      inputFormatters: const [GroupedNumberFormatter()],
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(_icon),
        suffixText: _unit,
        errorMaxLines: 3,
      ),
    );
  }
}

/// Keeps the cursor behind the same digit.
class GroupedNumberFormatter extends TextInputFormatter {
  const GroupedNumberFormatter();

  static const _maxDigits = 10;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final number = Formatters.numberOf(newValue.text);
    if (number == null) return TextEditingValue.empty;
    if ('$number'.length > _maxDigits) return oldValue;
    final text = Formatters.grouped(number);

    final end = newValue.selection.end.clamp(0, newValue.text.length);
    var digitsAfter = Formatters.digitsOf(newValue.text.substring(end)).length;
    var offset = text.length;
    while (digitsAfter > 0 && offset > 0) {
      offset--;
      if (text[offset] != '.') digitsAfter--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
