import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/app_user.dart';
import '../../models/customer.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/customer_form_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/form_page.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/full_name_field.dart';
import '../../widgets/phone_field.dart';

/// Adds a customer, or changes [customer].
class CustomerSheet extends StatefulWidget {
  const CustomerSheet._({required this.user, required this.customer});

  final AppUser user;
  final Customer? customer;

  static Future<void> show(BuildContext context, {Customer? customer}) async {
    final user = context.read<SessionProvider>().user;
    if (user == null) return;
    await showFormSheet<void>(
      context,
      builder: (_) => ChangeNotifierProvider(
        create: (context) => CustomerFormProvider(
          customers: context.read(),
          connectivity: context.read(),
          changes: context.read(),
        ),
        child: CustomerSheet._(user: user, customer: customer),
      ),
    );
  }

  @override
  State<CustomerSheet> createState() => _CustomerSheetState();
}

class _CustomerSheetState extends State<CustomerSheet> with FormSubmitter {
  late final _fullName = TextEditingController(text: widget.customer?.fullName);
  late final _phone = TextEditingController(
    text: Formatters.phone(widget.customer?.phone ?? ''),
  );
  late final _email = TextEditingController(text: widget.customer?.email);

  @override
  void dispose() {
    _fullName.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = context.read<CustomerFormProvider>();
    final navigator = Navigator.of(context);
    final email = _email.text.trim();
    final isSaved = await submit(
      () => form.save(
        widget.user,
        current: widget.customer,
        fullName: _fullName.text.trim(),
        phone: Formatters.digitsOf(_phone.text),
        email: email.isEmpty ? null : email,
      ),
    );
    if (isSaved && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    const gap = SizedBox(height: AppSpacing.lg);

    return FormSheet(
      title: widget.customer == null ? 'Müşteri ekle' : 'Müşteriyi düzenle',
      formKey: formKey,
      error: error,
      action: BusyButton(
        label: 'Kaydet',
        isBusy: context.watch<CustomerFormProvider>().isBusy,
        onPressed: isOnline ? _save : null,
      ),
      children: [
        FullNameField(controller: _fullName),
        gap,
        PhoneField(controller: _phone),
        gap,
        TextFormField(
          controller: _email,
          validator: (value) =>
              (value ?? '').trim().isEmpty ? null : Validators.email(value),
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'E-posta (isteğe bağlı)',
            prefixIcon: Icon(Icons.mail_outline),
          ),
        ),
      ],
    );
  }
}
