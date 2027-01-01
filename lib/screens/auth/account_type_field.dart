import 'package:flutter/material.dart';

import '../../core/theme/app_dimens.dart';
import '../../models/account_type.dart';
import '../../widgets/icon_box.dart';

/// Nothing is chosen at first, so that nobody gets a type by accident.
class AccountTypeField extends StatelessWidget {
  const AccountTypeField({super.key, required this.onChanged});

  final ValueChanged<AccountType> onChanged;

  static IconData _iconOf(AccountType type) => switch (type) {
    AccountType.officeOwner => Icons.apartment_outlined,
    AccountType.agent => Icons.badge_outlined,
    AccountType.customer => Icons.home_outlined,
  };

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
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: _TypeCard(
                      type: type,
                      icon: _iconOf(type),
                      description: _describe(type),
                      isSelected: type == field.value,
                    ),
                  ),
              ],
            ),
          ),
          if (field.errorText case final message?)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.type,
    required this.icon,
    required this.description,
    required this.isSelected,
  });

  final AccountType type;
  final IconData icon;
  final String description;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: isSelected ? colors.surfaceContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: isSelected
            ? BorderSide(color: colors.primary, width: 2)
            : BorderSide(color: colors.outlineVariant),
      ),
      child: RadioListTile(
        value: type,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding: const EdgeInsets.only(left: AppSpacing.md),
        secondary: IconBox(icon),
        title: Text(type.label),
        subtitle: Text(description),
      ),
    );
  }
}
