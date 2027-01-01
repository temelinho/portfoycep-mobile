import 'package:flutter/material.dart';

import '../core/errors/app_exception.dart';
import '../core/theme/app_dimens.dart';
import 'form_page.dart';

/// Opens a [FormSheet] that stays above the keyboard.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: builder,
);

/// Short form at the bottom of the screen.
class FormSheet extends StatelessWidget {
  const FormSheet({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
    required this.action,
    this.error,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  /// The main button.
  final Widget action;

  /// Shown above the button.
  final AppException? error;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    const gap = SizedBox(height: AppSpacing.lg);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: formKey,
        autovalidateMode: AutovalidateMode.onUnfocus,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            gap,
            ...children,
            gap,
            if (error != null) ...[FormErrorMessage(error.message), gap],
            action,
          ],
        ),
      ),
    );
  }
}
