import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';

/// Row that scrolls sideways. A mouse drags it as well.
class DragStrip extends StatelessWidget {
  const DragStrip({
    super.key,
    required this.children,
    this.spacing = AppSpacing.sm,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context)
        .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: children,
      ),
    ),
  );
}
