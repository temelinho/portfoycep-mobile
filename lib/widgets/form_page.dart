import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/theme/app_dimens.dart';

/// Layout of a form screen. The main button stays visible above the keyboard,
/// except on very low screens, where it scrolls with the fields.
class FormPage extends StatefulWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.action,
    this.error,
    this.onBack,
    this.actions,
    this.banner,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  /// The main button.
  final Widget action;

  /// Shown above the button.
  final AppException? error;

  /// Shows a back button and handles the back key of the device.
  final VoidCallback? onBack;

  /// Buttons of the app bar.
  final List<Widget>? actions;

  /// Stays above the fields, such as the connection warning.
  final Widget? banner;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  static const _minHeightForFixedAction = 280.0;

  /// Keeps the focus and texts when the layout changes with the keyboard.
  final _fieldsKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final onBack = widget.onBack;
    final error = widget.error;

    final fields = KeyedSubtree(
      key: _fieldsKey,
      child: Form(
        key: widget.formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.children,
          ),
        ),
      ),
    );
    final action = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            FormErrorMessage(error.message),
            const SizedBox(height: AppSpacing.md),
          ],
          widget.action,
        ],
      ),
    );

    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          leading: onBack == null ? null : BackButton(onPressed: onBack),
          actions: widget.actions,
        ),
        body: SafeArea(
          child: Column(
            children: [
              ?widget.banner,
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.contentMaxWidth,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const padding = EdgeInsets.all(AppSpacing.lg);
                        if (constraints.maxHeight < _minHeightForFixedAction) {
                          return SingleChildScrollView(
                            child: Column(
                              children: [
                                Padding(padding: padding, child: fields),
                                action,
                              ],
                            ),
                          );
                        }
                        return Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: padding,
                                child: fields,
                              ),
                            ),
                            action,
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FormErrorMessage extends StatelessWidget {
  const FormErrorMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;

    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Validates and submits the form of a screen. A server error is kept in
/// [error] and never clears the fields.
mixin FormSubmitter<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  AppException? error;

  /// Returns true when [action] succeeded.
  Future<bool> submit(Future<void> Function() action) async {
    final invalid = formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      await Scrollable.ensureVisible(
        invalid.first.context,
        alignment: 0.1,
        duration: const Duration(milliseconds: 200),
      );
      return false;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => error = null);
    try {
      await action();
      return true;
    } on AppException catch (e) {
      if (mounted) setState(() => error = e);
      return false;
    }
  }
}
