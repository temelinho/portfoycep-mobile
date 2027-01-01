import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/permission.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/customers_provider.dart';
import '../../providers/permission_provider.dart';
import '../../widgets/user_avatar.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';
import 'customer_sheet.dart';

/// SCR-16.
class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canManage =
        context.watch<PermissionProvider>().can(Permission.customerManage) &&
        context.watch<ConnectivityProvider>().isOnline;
    void add() => CustomerSheet.show(context);

    return ListPage(
      title: 'Müşteriler',
      list: context.watch<CustomersProvider>(),
      emptyMessage: 'Henüz müşteri kaydı yok.',
      emptyIcon: Icons.people_outline,
      emptyActionLabel: canManage ? 'Müşteri ekle' : null,
      onEmptyAction: canManage ? add : null,
      action: canManage ? AddButton(label: 'Ekle', onPressed: add) : null,
      itemBuilder: (context, customer) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        leading: UserAvatar(fullName: customer.fullName, radius: 21),
        title: Text(customer.fullName),
        subtitle: Text(
          [
            Formatters.phone(customer.phone),
            if (customer.userId != null) 'Uygulamayı kullanıyor',
          ].join(' · '),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.customerPath(customer.id)),
      ),
    );
  }
}
