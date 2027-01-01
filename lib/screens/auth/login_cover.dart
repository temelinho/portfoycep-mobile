import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';

/// Drawing at the top of the sign-in page that fades into the page.
class LoginCover extends StatelessWidget {
  const LoginCover({super.key});

  @override
  Widget build(BuildContext context) {
    final page = Theme.of(context).scaffoldBackgroundColor;
    final isWide = MediaQuery.sizeOf(context).width >= AppSizes.wideLayout;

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
          // The fade also covers the last, partly filled row of pixels.
          padding: const EdgeInsets.only(bottom: 1),
          child: Image.asset(
            'assets/images/villa.webp',
            height: 230,
            width: double.infinity,
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}
