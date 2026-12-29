import 'package:flutter/material.dart';

import '../core/utils/validators.dart';

class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final onSubmitted = this.onSubmitted;

    return TextFormField(
      controller: controller,
      validator: Validators.email,
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: const InputDecoration(labelText: 'E-posta', errorMaxLines: 3),
    );
  }
}
