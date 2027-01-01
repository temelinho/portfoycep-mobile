import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';

/// Small button beside the page title.
class InviteButton extends StatelessWidget {
  const InviteButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: const StadiumBorder(),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Davet et'),
    );
  }
}
