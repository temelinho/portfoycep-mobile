import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/theme/status_colors.dart';

/// Asks the user to verify their address. A null callback closes its button.
class EmailVerificationBanner extends StatelessWidget {
  const EmailVerificationBanner({
    super.key,
    required this.email,
    required this.secondsLeft,
    required this.onCheck,
    required this.onResend,
  });

  final String email;

  /// Shown on the button until the e-mail can be sent again.
  final int secondsLeft;
  final VoidCallback? onCheck;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!.of(StatusTone.pending);
    final buttonStyle = TextButton.styleFrom(
      foregroundColor: colors.foreground,
    );

    return Card(
      color: colors.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.mark_email_unread_outlined,
                  color: colors.foreground,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'E-postanızı doğrulayın',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '$email adresine gönderdiğimiz bağlantıya dokunun.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.foreground,
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                TextButton(
                  style: buttonStyle,
                  onPressed: secondsLeft > 0 ? null : onResend,
                  child: Text(
                    secondsLeft > 0
                        ? 'Yeniden gönder ($secondsLeft)'
                        : 'Yeniden gönder',
                  ),
                ),
                TextButton(
                  style: buttonStyle,
                  onPressed: onCheck,
                  child: const Text('Doğruladım'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
