import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/session_provider.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/email_field.dart';
import '../../widgets/form_page.dart';
import '../../widgets/password_field.dart';
import 'login_cover.dart';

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

    final text = Theme.of(context).textTheme;

    return FormPage(
      title: 'Giriş yap',
      cover: const LoginCover(),
      formKey: formKey,
      error: error,
      action: BusyButton(
        label: 'Giriş yap',
        isBusy: isBusy,
        onPressed: _signIn,
      ),
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Hesabınız yok mu?'),
          TextButton(
            onPressed: isBusy ? null : () => context.go(AppRoutes.register),
            child: const Text('Hesap oluştur'),
          ),
        ],
      ),
      children: [
        const BrandLogo(),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text('Doğru ev,\ndoğru kişi.', style: text.headlineMedium),
        ),
        const SizedBox(height: AppSpacing.xl),
        EmailField(controller: _email),
        const SizedBox(height: AppSpacing.md),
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
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Ofis yöneticisi, emlak danışmanı ve müşteriler aynı yerden giriş '
          'yapar. Hesabınızın türüne göre sayfanız açılır.',
          textAlign: TextAlign.center,
          style: text.bodySmall,
        ),
      ],
    );
  }
}
