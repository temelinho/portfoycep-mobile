import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/state/view_state.dart';
import '../core/theme/app_dimens.dart';

/// Shows the loading, empty, error and data states of a screen (AR-08).
class StateView<T> extends StatelessWidget {
  const StateView({
    super.key,
    required this.state,
    required this.builder,
    required this.onRetry,
    required this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.loading,
  }) : assert(
         (emptyActionLabel == null) == (onEmptyAction == null),
         'The empty action needs both a label and a callback.',
       );

  final ViewState<T> state;
  final Widget Function(BuildContext context, T value) builder;
  final VoidCallback onRetry;
  final String emptyMessage;
  final IconData emptyIcon;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// Replaces the default indicator, for example with a skeleton list.
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ViewLoading<T>() =>
        loading ??
            const Center(
              child: CircularProgressIndicator(semanticsLabel: 'Yükleniyor'),
            ),
      ViewEmpty<T>() => MessageView(
        icon: emptyIcon,
        message: emptyMessage,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      ),
      ViewError<T>(:final error) => MessageView(
        icon: error.kind == AppErrorKind.network
            ? Icons.wifi_off
            : Icons.error_outline,
        message: error.message,
        actionLabel: 'Tekrar dene',
        onAction: onRetry,
      ),
      ViewData<T>(:final value) => builder(context, value),
    };
  }
}

/// A centered icon and message, with optional buttons.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = actionLabel;
    final secondary = secondaryLabel;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (label != null) ...[
              const SizedBox(height: AppSpacing.lg),
              FilledButton(onPressed: onAction, child: Text(label)),
            ],
            if (secondary != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(onPressed: onSecondary, child: Text(secondary)),
            ],
          ],
        ),
      ),
    );
  }
}
