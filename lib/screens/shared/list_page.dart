import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/state/view_state.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/paged_list.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/paged_list_view.dart';
import '../../widgets/state_view.dart';

/// Page with a list that is read page by page. Refreshed by pulling down, or
/// with the button on devices that use a mouse.
class ListPage<T> extends StatelessWidget {
  const ListPage({
    super.key,
    required this.title,
    required this.list,
    required this.itemBuilder,
    required this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.actions = const [],
    this.header,
    this.floatingAction,
  });

  final String title;
  final PagedList<T> list;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final List<Widget> actions;

  /// Stays above the list, such as a filter.
  final Widget? header;
  final Widget? floatingAction;

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    // Without items there is nothing to keep on the screen.
    if (list.state is! ViewData<List<T>>) return list.reload();
    try {
      await list.refresh();
    } on AppException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          ...actions,
          IconButton(
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
            onPressed: () => _refresh(context),
          ),
        ],
      ),
      floatingActionButton: floatingAction,
      body: SafeArea(
        child: Column(
          children: [
            if (!isOnline) const OfflineBanner(),
            ?header,
            Expanded(
              child: ListenableBuilder(
                listenable: list,
                builder: (context, _) => StateView(
                  state: list.state,
                  onRetry: list.reload,
                  emptyMessage: emptyMessage,
                  emptyIcon: emptyIcon,
                  emptyActionLabel: emptyActionLabel,
                  onEmptyAction: onEmptyAction,
                  builder: (context, items) => PagedListView(
                    items: items,
                    itemBuilder: itemBuilder,
                    onRefresh: () => _refresh(context),
                    hasMore: list.hasMore,
                    onLoadMore: list.loadMore,
                    moreError: list.moreError,
                    bottomSpace: floatingAction == null ? 0 : 72,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
