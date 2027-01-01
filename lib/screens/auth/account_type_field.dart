import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/account_type.dart';

/// Nothing is chosen at first, so that nobody gets a type by accident.
class AccountTypeField extends StatelessWidget {
  const AccountTypeField({super.key, required this.onChanged});

  final ValueChanged<AccountType> onChanged;

  static String _describe(AccountType type) => switch (type) {
    AccountType.officeOwner =>
      'Emlak ofisinizi kurar ve danışmanlarınızı yönetirsiniz.',
    AccountType.agent => 'Bir ofisin davetiyle o ofiste çalışırsınız.',
    AccountType.customer =>
      'İlanlara bakar veya ofisteki mülklerinizi takip edersiniz.',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FormField<AccountType>(
      validator: (value) => value == null ? 'Hesap türünü seçin.' : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Hesap türü', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Bu seçim sonradan değiştirilemez.',
            style: theme.textTheme.bodySmall,
          ),
          RadioGroup<AccountType>(
            groupValue: field.value,
            onChanged: (type) {
              if (type == null) return;
              field
                ..didChange(type)
                ..validate();
              onChanged(type);
            },
            child: Column(
              children: [
                for (final type in AccountType.values)
                  RadioListTile(
                    value: type,
                    contentPadding: EdgeInsets.zero,
                    title: Text(type.label),
                    subtitle: Text(_describe(type)),
                  ),
              ],
            ),
          ),
          if (field.errorText case final message?)
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }
}
