import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/email_field.dart';
import '../../widgets/form_page.dart';
import '../../widgets/password_field.dart';

/// SCR-02. The router opens the next page when the session starts.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with FormSubmitter {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() => submit(
    () => context.read<SessionProvider>().signIn(
      email: _email.text.trim(),
      password: _password.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);

    return FormPage(
      title: 'Giriş yap',
      formKey: formKey,
      error: error,
      action: BusyButton(
        label: 'Giriş yap',
        isBusy: isBusy,
        onPressed: _signIn,
      ),
      children: [
        EmailField(controller: _email),
        const SizedBox(height: AppSpacing.lg),
        PasswordField(
          controller: _password,
          // The password rules apply only to new passwords.
          validator: (value) =>
              (value ?? '').isEmpty ? 'Parolanızı yazın.' : null,
          onSubmitted: _signIn,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: isBusy
                ? null
                : () => context.go(AppRoutes.forgotPassword),
            child: const Text('Parolamı unuttum'),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Hesabınız yok mu?', textAlign: TextAlign.center),
        TextButton(
          onPressed: isBusy ? null : () => context.go(AppRoutes.register),
          child: const Text('Hesap oluştur'),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Ofis yöneticisi, emlak danışmanı ve müşteriler aynı yerden giriş '
          'yapar. Hesabınızın türüne göre sayfanız açılır.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
