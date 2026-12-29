import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/email_field.dart';
import '../../widgets/form_page.dart';

/// SCR-04.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with FormSubmitter {
  final _email = TextEditingController();
  bool _isSent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _openLogin() => context.go(AppRoutes.login);

  Future<void> _send() async {
    final session = context.read<SessionProvider>();
    final isSent = await submit(
      () => session.sendPasswordReset(_email.text.trim()),
    );
    if (isSent && mounted) setState(() => _isSent = true);
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);

    return FormPage(
      title: 'Parola sıfırlama',
      formKey: formKey,
      error: error,
      onBack: _openLogin,
      action: _isSent
          ? FilledButton(onPressed: _openLogin, child: const Text('Girişe dön'))
          : BusyButton(
              label: 'Bağlantı gönder',
              isBusy: isBusy,
              onPressed: _send,
            ),
      children: _isSent
          ? [
              Icon(
                Icons.mark_email_read_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              // Same text for every address, so that nobody can find out who
              // has an account.
              const Text(
                'Bu adrese kayıtlı bir hesap varsa bağlantı gönderdik.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'E-posta birkaç dakika içinde gelmezse istenmeyen posta '
                'klasörüne bakın.',
                textAlign: TextAlign.center,
              ),
            ]
          : [
              const Text(
                'E-posta adresinizi yazın, yeni parola belirlemeniz için '
                'bağlantı gönderelim.',
              ),
              const SizedBox(height: AppSpacing.lg),
              EmailField(
                controller: _email,
                textInputAction: TextInputAction.done,
                onSubmitted: _send,
              ),
            ],
    );
  }
}
