import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../models/customer_request.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/request_row.dart';
import '../shared/add_button.dart';
import '../shared/list_page.dart';
import '../shared/run_action.dart';

/// SCR-19.
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final requests = context.watch<RequestsProvider>();
    final isFull = switch (requests.state) {
      ViewData(:final value) => value.length >= CustomerRequest.limit,
      _ => false,
    };
    void add() => context.push(AppRoutes.newRequest);

    return ListPage(
      title: 'Taleplerim',
      list: requests,
      emptyMessage:
          'Aradığınız mülkü yazın, uyan ilan yayına alınınca bildirelim.',
      emptyIcon: Icons.manage_search,
      emptyActionLabel: 'Talep oluştur',
      onEmptyAction: add,
      // BR-16
      action: isFull ? null : AddButton(label: 'Ekle', onPressed: add),
      itemBuilder: (context, request) => RequestRow(
        request: request,
        showsStatus: true,
        trailing: _RequestMenu(request),
        onTap: () => context.push(AppRoutes.requestMatchesPath(request.id)),
      ),
    );
  }
}

class _RequestMenu extends StatelessWidget {
  const _RequestMenu(this.request);

  final CustomerRequest request;

  Future<void> _change(
    BuildContext context,
    RequestStatus status,
    String done,
  ) {
    final requests = context.read<RequestsProvider>();
    return runAction(
      context,
      () => requests.changeStatus(request, status),
      done: done,
    );
  }

  Future<void> _close(BuildContext context) async {
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: 'Talebi kapat',
      message: 'Talep listenizden kalkacak ve yeniden açılamayacak.',
      confirmLabel: 'Kapat',
      isDestructive: true,
    );
    if (!isConfirmed || !context.mounted) return;
    await _change(context, RequestStatus.closed, 'Talep kapatıldı.');
  }

  @override
  Widget build(BuildContext context) {
    final isActive = request.status == RequestStatus.active;
    return PopupMenuButton<void>(
      tooltip: 'Talep işlemleri',
      enabled:
          context.watch<ConnectivityProvider>().isOnline &&
          !context.watch<RequestsProvider>().isBusy,
      itemBuilder: (_) => [
        PopupMenuItem(
          onTap: () => context.push(AppRoutes.editRequestPath(request.id)),
          child: const Text('Düzenle'),
        ),
        PopupMenuItem(
          onTap: () => isActive
              ? _change(
                  context,
                  RequestStatus.paused,
                  'Talep duraklatıldı, bildirim gelmeyecek.',
                )
              : _change(context, RequestStatus.active, 'Talep yeniden etkin.'),
          child: Text(isActive ? 'Duraklat' : 'Etkinleştir'),
        ),
        PopupMenuItem(onTap: () => _close(context), child: const Text('Kapat')),
      ],
    );
  }
}
