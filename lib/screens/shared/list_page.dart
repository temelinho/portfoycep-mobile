import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_exception.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/paged_list.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/page_bar.dart';
import '../../widgets/paged_list_view.dart';
import '../../widgets/state_view.dart';

/// Page with a list that is read page by page. Refreshed by
/// pulling down, or with the button on devices that use a mouse.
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
    this.tabs,
    this.action,
    this.filter,
    this.onRefreshed,
  });

  final String title;
  final PagedList<T> list;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// Beside the refresh button, which is in the app bar without them.
  final Widget? tabs;

  /// Button beside the title.
  final Widget? action;

  /// Stays above the list.
  final Widget? filter;

  /// Called together with a refresh, to read what the page shows besides the
  /// list.
  final VoidCallback? onRefreshed;

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    onRefreshed?.call();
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
    final tabs = this.tabs;
    final refreshButton = IconButton(
      tooltip: 'Yenile',
      icon: const Icon(Icons.refresh),
      onPressed: () => _refresh(context),
    );

    return Scaffold(
      appBar: PageBar(
        // Stays complete beside the button when the text is enlarged.
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
        actions: [
          if (tabs == null) refreshButton,
          if (action case final action?)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.lg),
              child: action,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!isOnline) const OfflineBanner(),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (tabs != null) ...[
                      Row(
                        children: [
                          Expanded(child: tabs),
                          refreshButton,
                        ],
                      ),
                      const Divider(),
                    ],
                    if (filter case final filter?)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: filter,
                      ),
                  ],
                ),
              ),
            ),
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
