import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../providers/session_provider.dart';
import '../../widgets/confirm_dialog.dart';

/// Asks first, then ends the session. The router opens the login screen.
Future<void> confirmSignOut(BuildContext context) async {
  final session = context.read<SessionProvider>();
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await ConfirmDialog.show(
    context,
    title: 'Çıkış yap',
    message: 'Yeniden girmek için e-postanızı ve parolanızı yazmanız gerekir.',
    confirmLabel: 'Çıkış yap',
  );
  if (!confirmed) return;
  try {
    await session.signOut();
  } on AppException catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(error.message)));
  }
}
