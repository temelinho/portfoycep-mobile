import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/city.dart';
import '../../models/office.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/office_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/session_state.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_page.dart';
import '../../widgets/location_fields.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/phone_field.dart';
import '../../widgets/state_view.dart';

/// SCR-28. A customer founds an office, its owner edits it.
class OfficeFormScreen extends StatelessWidget {
  const OfficeFormScreen({super.key, required this.isNew});

  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>().state;
    // For a moment while the session ends, before the router reacts.
    if (session is! SessionSignedIn) return const Scaffold();

    final title = isNew ? 'Ofis kur' : 'Ofis bilgileri';
    final office = context.watch<OfficeProvider>();
    final locations = context.watch<LocationProvider>();

    Widget form(List<City> cities, Office? saved) => _OfficeForm(
      title: title,
      cities: cities,
      ownerId: session.user.id,
      saved: saved,
    );

    if (locations.state case ViewData(value: final cities)) {
      if (isNew) return form(cities, null);
      if (office.state case ViewData(value: final saved)) {
        return form(cities, saved);
      }
    }
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: switch (office.state) {
        ViewError() && final state when !isNew => StateView(
          state: state,
          onRetry: office.retry,
          emptyMessage: '',
          builder: (_, _) => const SizedBox(),
        ),
        _ => StateView(
          state: locations.state,
          onRetry: locations.retry,
          emptyMessage: '',
          // The cities are ready, the office is still being read.
          builder: (_, _) => const Center(child: CircularProgressIndicator()),
        ),
      },
    );
  }
}

class _OfficeForm extends StatefulWidget {
  const _OfficeForm({
    required this.title,
    required this.cities,
    required this.ownerId,
    required this.saved,
  });

  final String title;
  final List<City> cities;
  final String ownerId;

  /// Null while founding.
  final Office? saved;

  @override
  State<_OfficeForm> createState() => _OfficeFormState();
}

class _OfficeFormState extends State<_OfficeForm> with FormSubmitter {
  late final _id = widget.saved?.id ?? context.read<OfficeProvider>().newId();
  late final _name = TextEditingController(text: widget.saved?.name);
  late final _phone = TextEditingController(
    text: Formatters.phone(widget.saved?.phone ?? ''),
  );
  late final _address = TextEditingController(text: widget.saved?.address);
  late String? _cityId = widget.saved?.cityId;
  late String? _districtId = widget.saved?.districtId;

  bool get _isNew => widget.saved == null;

  /// The values on the screen.
  Office get _draft => Office(
    id: _id,
    name: _name.text.trim(),
    phone: Formatters.digitsOf(_phone.text),
    address: _address.text.trim(),
    cityId: _cityId ?? '',
    districtId: _districtId ?? '',
    ownerId: widget.ownerId,
  );

  @override
  void initState() {
    super.initState();
    for (final field in [_name, _phone, _address]) {
      field.addListener(_onEdited);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  /// Opens or closes the save button.
  void _onEdited() => setState(() {});

  Future<void> _save() async {
    final offices = context.read<OfficeProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (await submit(() => offices.update(_draft))) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ofis bilgileri güncellendi.')),
      );
    }
  }

  Future<void> _found() async {
    final offices = context.read<OfficeProvider>();
    final messenger = ScaffoldMessenger.of(context);
    var isConfirmed = false;
    final isDone = await submit(() async {
      isConfirmed = await ConfirmDialog.show(
        context,
        title: 'Ofis kur',
        message:
            '${_draft.name} ofisinin sahibi olacaksınız. Ofis sahipliği '
            'sonradan bırakılamaz ve devredilemez.',
        confirmLabel: 'Ofisi kur',
      );
      if (isConfirmed) await offices.found(_draft);
    });
    if (!isDone || !isConfirmed) return;
    messenger.showSnackBar(const SnackBar(content: Text('Ofisiniz kuruldu.')));
    // The router may have left this page already, because the role changed.
    if (mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    final isBusy = context.watch<OfficeProvider>().isBusy;
    const gap = SizedBox(height: AppSpacing.lg);

    return FormPage(
      title: widget.title,
      formKey: formKey,
      error: error,
      banner: isOnline ? null : const OfflineBanner(),
      action: BusyButton(
        label: _isNew ? 'Ofis kur' : 'Kaydet',
        isBusy: isBusy,
        onPressed: !isOnline || _draft == widget.saved
            ? null
            : _isNew
            ? _found
            : _save,
      ),
      children: [
        TextFormField(
          controller: _name,
          validator: Validators.officeName,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Ofis adı',
            prefixIcon: Icon(Icons.apartment_outlined),
            errorMaxLines: 3,
          ),
        ),
        gap,
        PhoneField.office(controller: _phone),
        gap,
        LocationFields(
          cities: widget.cities,
          cityId: _cityId,
          districtId: _districtId,
          onChanged: (cityId, districtId) => setState(() {
            _cityId = cityId;
            _districtId = districtId;
          }),
        ),
        gap,
        TextFormField(
          controller: _address,
          validator: Validators.officeAddress,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.streetAddress,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Adres',
            prefixIcon: Icon(Icons.place_outlined),
            errorMaxLines: 3,
          ),
        ),
      ],
    );
  }
}
