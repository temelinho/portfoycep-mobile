import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';

/// Icon on a tinted square, in front of a row.
class IconBox extends StatelessWidget {
  const IconBox(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Icon(icon, size: 21, color: colors.onPrimaryContainer),
      ),
    );
  }
}
