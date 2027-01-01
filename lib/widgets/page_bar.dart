import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';

/// App bar that stays above the content of the page on wide screens.
class PageBar extends StatelessWidget implements PreferredSizeWidget {
  const PageBar({
    super.key,
    required this.title,
    this.leading,
    this.actions,
    this.maxWidth = AppSizes.contentMaxWidth,
  });

  final Widget title;
  final Widget? leading;
  final List<Widget>? actions;
  final double maxWidth;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: AppBar(title: title, leading: leading, actions: actions),
      ),
    );
  }
}
