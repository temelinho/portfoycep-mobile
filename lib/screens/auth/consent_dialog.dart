import 'package:flutter/material.dart';

/// Information about personal data (FR-AUTH-09). The approved text is in
/// docs/prompts/013-account-session-code.md.
class ConsentDialog extends StatelessWidget {
  const ConsentDialog({super.key});

  static const _text =
      'PortföyCep bir üniversite ders projesidir.\n\n'
      'Hesabınız için adınızı, e-posta adresinizi, telefon numaranızı ve '
      'eklerseniz profil fotoğrafınızı saklarız. Bu bilgiler giriş yapmanız '
      've emlak ofisinin sizinle iletişim kurabilmesi için kullanılır.\n\n'
      "Bilgileriniz Google Firebase'in Almanya'daki (Frankfurt) veritabanında "
      "tutulur. Hesap ve giriş bilgileriniz Google'ın kimlik doğrulama "
      'hizmetinde saklanır; bu hizmet verileri başka ülkelerde de '
      'işleyebilir.\n\n'
      'Randevu istediğinizde veya teklif verdiğinizde adınızı ve telefonunuzu '
      'yalnızca ilanın danışmanı ve ofis yöneticisi görür. Emlak danışmanı '
      'olursanız adınız, telefonunuz ve fotoğrafınız ilanlarınızda herkese '
      'görünür. Bilgileriniz reklam için kullanılmaz ve satılmaz.\n\n'
      'Bilgilerinizi Profil ekranından düzeltebilirsiniz.';

  static Future<void> show(BuildContext context) =>
      showDialog<void>(context: context, builder: (_) => const ConsentDialog());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Kişisel verileriniz'),
      content: const Text(_text),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Kapat'),
        ),
      ],
    );
  }
}

/// Unchecked at first; the form cannot be sent without it.
class ConsentField extends StatelessWidget {
  const ConsentField({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormField<bool>(
      initialValue: false,
      validator: (value) =>
          value ?? false ? null : 'Devam etmek için onaylayın.',
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckboxListTile(
            value: field.value,
            onChanged: (value) {
              field
                ..didChange(value)
                ..validate();
            },
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            isError: field.hasError,
            title: Text(
              'Bilgilendirme metnini okudum, onaylıyorum',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          if (field.errorText case final message?)
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          TextButton(
            onPressed: () => ConsentDialog.show(context),
            child: const Text('Bilgilendirme metnini oku'),
          ),
        ],
      ),
    );
  }
}
