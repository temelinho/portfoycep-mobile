import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/utils/validators.dart';

/// Asks for the reason of a reject, cancel or reopen action.
class ReasonDialog extends StatefulWidget {
  const ReasonDialog._({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.label,
    required this.validator,
  });

  final String title;

  /// Explains the result of the action.
  final String message;
  final String confirmLabel;
  final String label;
  final FormFieldValidator<String> validator;

  /// Returns null when the user gives up.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String label = 'Gerekçe',
    FormFieldValidator<String> validator = Validators.reason,
  }) => showDialog<String>(
    context: context,
    builder: (_) => ReasonDialog._(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      label: label,
      validator: validator,
    ),
  );

  @override
  State<ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<ReasonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.message),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _reason,
              autofocus: true,
              validator: widget.validator,
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: widget.label,
                errorMaxLines: 3,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _confirm, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
