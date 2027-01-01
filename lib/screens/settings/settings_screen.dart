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

  static const _themes = {
    ThemeMode.light: (Icons.light_mode_outlined, 'Açık'),
    ThemeMode.dark: (Icons.dark_mode_outlined, 'Koyu'),
    ThemeMode.system: (Icons.settings_suggest_outlined, 'Sistem'),
  };

  @override
  Widget build(BuildContext context) {
    final themes = context.watch<ThemeProvider>();
    final isBusy = context.select<SessionProvider, bool>((s) => s.isBusy);

    return SignedInPage(
      title: 'Ayarlar',
      children: [
        Text('Tema', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        RadioGroup<ThemeMode>(
          groupValue: themes.mode,
          onChanged: (mode) {
            if (mode != null) themes.select(mode);
          },
          child: Card(
            child: Column(
              children: [
                for (final MapEntry(key: mode, value: (icon, label))
                    in _themes.entries)
                  RadioListTile(
                    value: mode,
                    secondary: Icon(icon),
                    title: Text(label),
                    controlAffinity: ListTileControlAffinity.trailing,
                  ),
              ],
            ),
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
