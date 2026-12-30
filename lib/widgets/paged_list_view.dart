import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/theme/app_dimens.dart';

/// A list that reads the next page when its end comes near and is refreshed
/// by pulling it down (AR-16, AR-17).
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    required this.onRefresh,
    required this.hasMore,
    required this.onLoadMore,
    this.moreError,
    this.bottomSpace = 0,
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final bool hasMore;
  final VoidCallback onLoadMore;

  /// Why the next page could not be read.
  final AppException? moreError;

  /// Keeps the last item clear of a floating button.
  final double bottomSpace;

  @override
  Widget build(BuildContext context) {
    final error = moreError;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // The whole width can be scrolled, the content stays narrow.
          final side = (constraints.maxWidth - AppSizes.contentMaxWidth) / 2;
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg + (side > 0 ? side : 0),
              AppSpacing.lg,
              AppSpacing.lg + (side > 0 ? side : 0),
              AppSpacing.lg + bottomSpace,
            ),
            itemCount: items.length + (hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              if (index < items.length) {
                return itemBuilder(context, items[index]);
              }
              if (error == null) {
                return _NextPage(
                  // Asks again after each page.
                  key: ValueKey(items.length),
                  onVisible: onLoadMore,
                );
              }
              return Column(
                children: [
                  Text(error.message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: onLoadMore,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NextPage extends StatefulWidget {
  const _NextPage({super.key, required this.onVisible});

  final VoidCallback onVisible;

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onVisible();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
      ),
    );
  }
}
