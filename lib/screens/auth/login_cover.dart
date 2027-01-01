import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';

/// Drawing at the top of the sign-in page that fades into the page.
class LoginCover extends StatelessWidget {
  const LoginCover({super.key});

  /// Height of the logo, the title, both fields and the button. The drawing
  /// gets smaller on low screens, so that the fields stay visible.
  static const _restOfPage = 470.0;

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    final screen = MediaQuery.sizeOf(context);
    final isWide = screen.width >= AppSizes.wideLayout;

    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(isWide ? AppRadius.sheet : 0),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.62, 1],
            colors: [page.withValues(alpha: 0), page],
          ),
        ),
        child: Padding(
          // The fade also covers the partly filled pixels at the edges.
          padding: const EdgeInsets.fromLTRB(1, 0, 1, 1),
          child: Image.asset(
            'assets/images/villa.webp',
            height: (screen.height - _restOfPage).clamp(110, 230),
            width: double.infinity,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
