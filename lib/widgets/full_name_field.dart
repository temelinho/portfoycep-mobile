import 'package:flutter/material.dart';

import '../core/utils/validators.dart';

class FullNameField extends StatelessWidget {
  const FullNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: Validators.fullName,
      textCapitalization: TextCapitalization.words,
      autofillHints: const [AutofillHints.name],
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Ad soyad',
        prefixIcon: Icon(Icons.person_outline),
        errorMaxLines: 3,
      ),
    );
  }
}
