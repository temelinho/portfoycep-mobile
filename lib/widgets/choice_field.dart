import 'package:flutter/material.dart';

/// Form field with a few choices. A null key means "any".
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.icon,
    required this.value,
    required this.choices,
    required this.onChanged,
    this.validator,
  });

  final String label;
  final IconData icon;
  final T? value;
  final Map<T?, String> choices;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T?>(
    initialValue: value,
    isExpanded: true,
    style: Theme.of(context).textTheme.bodyLarge,
    menuMaxHeight: 400,
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    items: [
      for (final MapEntry(:key, :value) in choices.entries)
        DropdownMenuItem(value: key, child: Text(value)),
    ],
    validator: validator,
    onChanged: onChanged,
  );
}
