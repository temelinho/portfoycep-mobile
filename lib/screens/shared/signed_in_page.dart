import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../providers/connectivity_provider.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/page_bar.dart';

/// Page of a signed-in user, with the connection warning on top (NFR-05).
class SignedInPage extends StatelessWidget {
  const SignedInPage({
    super.key,
    required this.title,
    required this.children,
    this.actions,
    this.showsLogo = false,
  });

  final String title;
  final List<Widget>? actions;
  final List<Widget> children;

  /// Puts the logo in the app bar. The title is then part of [children].
  final bool showsLogo;

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return Scaffold(
      appBar: PageBar(
        // Smaller next to several buttons on narrow screens.
        title: showsLogo
            ? const FittedBox(fit: BoxFit.scaleDown, child: BrandLogo())
            : Text(title),
        actions: actions,
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!isOnline) const OfflineBanner(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSizes.contentMaxWidth,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: children,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page of one record, with the connection warning on top.
class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.bottom,
    this.isWide = false,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  /// The buttons, which stay visible.
  final Widget? bottom;

  /// Lets [child] use the whole width, so that it scrolls from the sides too.
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return Scaffold(
      appBar: PageBar(title: Text(title), actions: actions),
      body: SafeArea(
        child: Column(
          children: [
            if (!isOnline) const OfflineBanner(),
            Expanded(
              child: isWide
                  ? child
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppSizes.contentMaxWidth,
                        ),
                        child: child,
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottom,
    );
  }
}
