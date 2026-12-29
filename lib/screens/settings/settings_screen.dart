import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../providers/session_provider.dart';
import '../../providers/theme_provider.dart';
import '../auth/sign_out.dart';
import '../shared/signed_in_page.dart';

/// SCR-31.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _themeLabels = {
    ThemeMode.system: 'Sistem',
    ThemeMode.light: 'Açık',
    ThemeMode.dark: 'Koyu',
  };

  @override
  Widget build(BuildContext context) {
    final themes = context.watch<ThemeProvider>();
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);

    return SignedInPage(
      title: 'Ayarlar',
      children: [
        Text('Tema', style: Theme.of(context).textTheme.titleMedium),
        RadioGroup<ThemeMode>(
          groupValue: themes.mode,
          onChanged: (mode) {
            if (mode != null) themes.select(mode);
          },
          child: Column(
            children: [
              for (final MapEntry(key: mode, value: label)
                  in _themeLabels.entries)
                RadioListTile(
                  value: mode,
                  title: Text(label),
                  contentPadding: EdgeInsets.zero,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: isBusy ? null : () => confirmSignOut(context),
          icon: const Icon(Icons.logout),
          label: const Text('Çıkış yap'),
        ),
      ],
    );
  }
}
