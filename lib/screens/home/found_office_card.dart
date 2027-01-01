import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../widgets/icon_box.dart';

class FoundOfficeCard extends StatelessWidget {
  const FoundOfficeCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const IconBox(Icons.add_business_outlined),
        title: const Text('Ofis kur'),
        subtitle: const Text(
          'Ofisinizi kurun, danışmanlarınızı davet edip birlikte yönetin.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.newOffice),
      ),
    );
  }
}
