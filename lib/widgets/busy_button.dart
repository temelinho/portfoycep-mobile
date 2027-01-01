import 'package:flutter/material.dart';

/// Main button of a form. Disabled, with an indicator, while the operation
/// runs (AR-09).
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.isBusy,
    required this.onPressed,
    this.isDestructive = false,
  });

  final String label;
  final bool isBusy;
  final VoidCallback? onPressed;

  /// Outlined, so that it does not look like the main button. The question
  /// that follows has a filled one.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return FilledButton(
      style: isDestructive
          ? FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              foregroundColor: colors.error,
              disabledBackgroundColor: Colors.transparent,
              side: BorderSide(
                color: isBusy || onPressed == null
                    ? colors.outlineVariant
                    : colors.error,
              ),
            )
          : null,
      onPressed: isBusy ? null : onPressed,
      child: isBusy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: '$label, işlem sürüyor',
              ),
            )
          : Text(label),
    );
  }
}
