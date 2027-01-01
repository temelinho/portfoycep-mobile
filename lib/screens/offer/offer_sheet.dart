import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../providers/connectivity_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/form_page.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/number_field.dart';

/// Amount and note of an offer, a counter offer or a new amount.
class OfferSheet extends StatefulWidget {
  const OfferSheet._({
    required this.title,
    required this.listPrice,
    required this.currentAmount,
    required this.onSubmit,
  });

  /// Names the action; also written on the button.
  final String title;
  final int listPrice;

  /// The latest amount of the other side.
  final int? currentAmount;
  final Future<void> Function(int amount, String? note) onSubmit;

  /// Returns true when it was sent.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required int listPrice,
    required Future<void> Function(int amount, String? note) onSubmit,
    int? currentAmount,
  }) async =>
      await showFormSheet<bool>(
        context,
        builder: (_) => OfferSheet._(
          title: title,
          listPrice: listPrice,
          currentAmount: currentAmount,
          onSubmit: onSubmit,
        ),
      ) ??
      false;

  @override
  State<OfferSheet> createState() => _OfferSheetState();
}

class _OfferSheetState extends State<OfferSheet> with FormSubmitter {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isBusy) return;
    final navigator = Navigator.of(context);
    final note = _note.text.trim();
    setState(() => _isBusy = true);
    final isSent = await submit(
      () => widget.onSubmit(
        Formatters.numberOf(_amount.text)!,
        note.isEmpty ? null : note,
      ),
    );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (isSent) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final current = widget.currentAmount;

    return FormSheet(
      title: widget.title,
      formKey: formKey,
      error: error,
      action: BusyButton(
        label: widget.title,
        isBusy: _isBusy,
        onPressed: isOnline ? _send : null,
      ),
      children: [
        Text('İlan fiyatı: ${Formatters.money(widget.listPrice)}'),
        if (current != null) Text('Son tutar: ${Formatters.money(current)}'),
        const SizedBox(height: AppSpacing.lg),
        NumberField.money(controller: _amount, label: 'Tutar'),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: _note,
          validator: Validators.optionalNote,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Not (isteğe bağlı)',
            helperText: 'Notu teklifin bütün tarafları ve mal sahibi görür.',
            helperMaxLines: 2,
          ),
        ),
      ],
    );
  }
}
