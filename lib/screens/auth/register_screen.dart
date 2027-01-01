import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/account_type.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/email_field.dart';
import '../../widgets/form_page.dart';
import '../../widgets/full_name_field.dart';
import '../../widgets/password_field.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/read_only_field.dart';
import 'account_type_field.dart';
import 'consent_dialog.dart';
import 'sign_out.dart';

/// SCR-03. Turns into "complete your registration" when the account exists
/// but its document could not be written. The typed name and phone stay.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> with FormSubmitter {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  /// The form is not sent while this is null.
  AccountType? _accountType;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool isCompleting}) {
    final session = context.read<SessionProvider>();
    final fullName = _fullName.text.trim();
    final phone = Formatters.digitsOf(_phone.text);

    return submit(
      () => isCompleting
          ? session.completeRegistration(
              accountType: _accountType!,
              fullName: fullName,
              phone: phone,
            )
          : session.register(
              accountType: _accountType!,
              fullName: fullName,
              email: _email.text.trim(),
              phone: phone,
              password: _password.text,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final missing = switch (session.state) {
      final SessionProfileMissing state => state,
      _ => null,
    };
    final isCompleting = missing != null;
    void send() => _submit(isCompleting: isCompleting);
    const gap = SizedBox(height: AppSpacing.lg);

    return FormPage(
      title: isCompleting ? 'Kaydınızı tamamlayın' : 'Hesap oluştur',
      formKey: formKey,
      error: error,
      onBack: isCompleting ? null : () => context.go(AppRoutes.login),
      action: BusyButton(
        label: isCompleting ? 'Kaydı tamamla' : 'Hesap oluştur',
        isBusy: session.isBusy,
        onPressed: send,
      ),
      children: [
        if (isCompleting) ...[
          const Text('Hesabınız açıldı ancak bilgileriniz henüz kaydedilmedi.'),
          gap,
        ],
        AccountTypeField(
          key: const ValueKey('accountType'),
          onChanged: (type) => _accountType = type,
        ),
        gap,
        FullNameField(key: const ValueKey('fullName'), controller: _fullName),
        gap,
        if (missing != null)
          ReadOnlyField(
            label: 'E-posta',
            value: missing.account.email,
            icon: Icons.mail_outline,
          )
        else
          EmailField(controller: _email),
        gap,
        PhoneField(
          key: const ValueKey('phone'),
          controller: _phone,
          textInputAction: isCompleting
              ? TextInputAction.done
              : TextInputAction.next,
        ),
        gap,
        if (!isCompleting) ...[
          PasswordField(
            controller: _password,
            validator: Validators.password,
            helperText: 'En az 8 karakter, bir harf ve bir rakam',
            autofillHint: AutofillHints.newPassword,
          ),
          gap,
        ],
        const ConsentField(key: ValueKey('consent')),
        gap,
        TextButton(
          onPressed: session.isBusy
              ? null
              : isCompleting
              ? () => confirmSignOut(context)
              : () => context.go(AppRoutes.login),
          child: Text(
            isCompleting ? 'Çıkış yap' : 'Hesabınız var mı? Giriş yapın',
          ),
        ),
      ],
    );
  }
}
