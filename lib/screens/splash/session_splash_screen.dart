import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/state_view.dart';
import '../auth/sign_out.dart';
import 'splash_screen.dart';

/// SCR-01. Shown until the session is known.
class SessionSplashScreen extends StatelessWidget {
  const SessionSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();

    return switch (session.state) {
      SessionUnreadable(:final error) => Scaffold(
        body: SafeArea(
          child: MessageView(
            icon: Icons.cloud_off,
            message: 'Hesap bilgileriniz okunamadı. ${error.message}',
            actionLabel: 'Tekrar dene',
            onAction: session.isBusy ? null : session.retry,
            secondaryLabel: 'Çıkış yap',
            onSecondary: session.isBusy ? null : () => confirmSignOut(context),
          ),
        ),
      ),
      _ => const SplashScreen(),
    };
  }
}
