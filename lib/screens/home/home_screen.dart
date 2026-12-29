import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../auth/sign_out.dart';

/// SCR-05.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.isAccessDenied = false});

  /// Opened instead of a page that the role may not see.
  final bool isAccessDenied;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _reportDeniedAccess();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isAccessDenied) _reportDeniedAccess();
  }

  void _reportDeniedAccess() {
    if (!widget.isAccessDenied) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu sayfaya erişiminiz yok.')),
      );
      // Removes the mark from the address, so that it is shown only once.
      context.go(AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SessionProvider>().state;
    // For a moment while the session ends, before the router reacts.
    if (state is! SessionSignedIn) return const Scaffold();
    final firstName = state.user.fullName.split(' ').first;

    return Scaffold(
      appBar: AppBar(title: Text('Merhaba, $firstName')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            OutlinedButton(
              onPressed: () => confirmSignOut(context),
              child: const Text('Çıkış yap'),
            ),
          ],
        ),
      ),
    );
  }
}
