import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../models/auth_account.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/email_verification_provider.dart';
import '../../widgets/email_verification_banner.dart';

/// Shown while the address of [account] is not verified (FR-AUTH-06).
class EmailVerificationSection extends StatefulWidget {
  const EmailVerificationSection({super.key, required this.account});

  final AuthAccount account;

  @override
  State<EmailVerificationSection> createState() =>
      _EmailVerificationSectionState();
}

class _EmailVerificationSectionState extends State<EmailVerificationSection> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The user comes back from their mailbox.
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(_check(isSilent: true)),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check({bool isSilent = false}) async {
    final messenger = ScaffoldMessenger.of(context);
    String message;
    try {
      final isVerified = await context
          .read<EmailVerificationProvider>()
          .check();
      if (isSilent && !isVerified) return;
      message = isVerified
          ? 'E-postanız doğrulandı.'
          : 'E-postanız henüz doğrulanmamış. Gelen kutunuzdaki bağlantıya '
                'dokunun.';
    } on AppException catch (error) {
      if (isSilent) return;
      message = error.message;
    }
    _show(messenger, message);
  }

  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final isSent = await context.read<EmailVerificationProvider>().resend();
      if (isSent) _show(messenger, 'Doğrulama e-postası gönderildi.');
    } on AppException catch (error) {
      _show(messenger, error.message);
    }
  }

  static void _show(ScaffoldMessengerState messenger, String message) =>
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final verification = context.watch<EmailVerificationProvider>();
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final isOpen = isOnline && !verification.isBusy;

    return EmailVerificationBanner(
      email: widget.account.email,
      secondsLeft: verification.secondsLeft,
      onCheck: isOpen ? _check : null,
      onResend: isOpen ? _resend : null,
    );
  }
}
