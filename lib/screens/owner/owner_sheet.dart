import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_user.dart';
import '../../models/owner.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/owner_form_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/form_page.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/full_name_field.dart';
import '../../widgets/phone_field.dart';

/// Adds a property owner, or changes [owner].
class OwnerSheet extends StatefulWidget {
  const OwnerSheet._({required this.user, required this.owner});

  final AppUser user;
  final Owner? owner;

  /// Returns the saved record.
  static Future<Owner?> show(BuildContext context, {Owner? owner}) async {
    final user = context.read<SessionProvider>().user;
    if (user == null) return null;
    return showFormSheet<Owner>(
      context,
      builder: (_) => ChangeNotifierProvider(
        create: (context) => OwnerFormProvider(
          owners: context.read(),
          connectivity: context.read(),
        ),
        child: OwnerSheet._(user: user, owner: owner),
      ),
    );
  }

  @override
  State<OwnerSheet> createState() => _OwnerSheetState();
}

class _OwnerSheetState extends State<OwnerSheet> with FormSubmitter {
  late final _fullName = TextEditingController(text: widget.owner?.fullName);
  late final _phone = TextEditingController(
    text: Formatters.phone(widget.owner?.phone ?? ''),
  );

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = context.read<OwnerFormProvider>();
    final navigator = Navigator.of(context);
    final isSaved = await submit(
      () => form.save(
        widget.user,
        current: widget.owner,
        fullName: _fullName.text.trim(),
        phone: Formatters.digitsOf(_phone.text),
      ),
    );
    if (isSaved && mounted) navigator.pop(form.saved);
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;

    return FormSheet(
      title: widget.owner == null ? 'Mal sahibi ekle' : 'Mal sahibini düzenle',
      formKey: formKey,
      error: error,
      action: BusyButton(
        label: 'Kaydet',
        isBusy: context.watch<OwnerFormProvider>().isBusy,
        onPressed: isOnline ? _save : null,
      ),
      children: [
        FullNameField(controller: _fullName),
        const SizedBox(height: AppSpacing.lg),
        PhoneField(controller: _phone, textInputAction: TextInputAction.done),
      ],
    );
  }
}
