import 'package:flutter/material.dart';

/// A value that belongs to the form but cannot be changed there.
class ReadOnlyField extends StatelessWidget {
  const ReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.helperText = 'Değiştirilemez',
  });

  final String label;
  final String value;
  final String helperText;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        filled: false,
      ),
      child: Text(value),
    );
  }
}
