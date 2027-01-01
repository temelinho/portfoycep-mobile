import 'package:flutter/material.dart';

import '../core/utils/validators.dart';

class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    this.textInputAction = TextInputAction.next,
    this.validator = Validators.email,
    this.isOwnAddress = true,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final TextInputAction textInputAction;
  final FormFieldValidator<String> validator;

  /// False when the user types the address of somebody else.
  final bool isOwnAddress;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final onSubmitted = this.onSubmitted;

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      autofillHints: isOwnAddress
          ? const [AutofillHints.username, AutofillHints.email]
          : null,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted(),
      decoration: const InputDecoration(
        labelText: 'E-posta',
        prefixIcon: Icon(Icons.mail_outline),
        errorMaxLines: 3,
      ),
    );
  }
}
