import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/state/view_state.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/customer_request.dart';
import '../../models/property.dart';
import '../../providers/connectivity_provider.dart';
import '../../providers/request_form_provider.dart';
import '../../widgets/busy_button.dart';
import '../../widgets/choice_field.dart';
import '../../widgets/form_page.dart';
import '../../widgets/location_fields.dart';
import '../../widgets/number_field.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/state_view.dart';

/// SCR-20.
class RequestFormScreen extends StatelessWidget {
  const RequestFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final form = context.watch<RequestFormProvider>();
    if (form.state case ViewData(:final value)) return _RequestForm(value);
    return Scaffold(
      appBar: AppBar(title: const Text('Talep')),
      body: StateView(
        state: form.state,
        onRetry: form.reload,
        emptyMessage: '',
        builder: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _RequestForm extends StatefulWidget {
  const _RequestForm(this.data);

  final RequestFormData data;

  @override
  State<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends State<_RequestForm> with FormSubmitter {
  static const _maxBedrooms = 6;

  late final _saved = widget.data.request?.content;
  late final _minPrice = TextEditingController(text: _number(_saved?.minPrice));
  late final _maxPrice = TextEditingController(text: _number(_saved?.maxPrice));

  late TransactionType _transactionType =
      _saved?.transactionType ?? TransactionType.forSale;
  late PropertyType _propertyType =
      _saved?.propertyType ?? PropertyType.apartment;
  late String? _cityId = _saved?.cityId;
  late String? _districtId = _saved?.districtId;
  late int _minBedrooms = _saved?.minBedrooms ?? 0;

  /// Zero is saved when the lowest price is left empty.
  static String? _number(int? value) =>
      value == null || value == 0 ? null : Formatters.grouped(value);

  @override
  void dispose() {
    _minPrice.dispose();
    _maxPrice.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = context.read<RequestFormProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final isSaved = await submit(() {
      final city = widget.data.cities.firstWhere((city) => city.id == _cityId);
      final district = city.districts
          .where((district) => district.id == _districtId)
          .firstOrNull;
      return form.save(
        RequestContent(
          transactionType: _transactionType,
          propertyType: _propertyType,
          cityId: city.id,
          cityName: city.name,
          districtId: district?.id,
          districtName: district?.name,
          minPrice: Formatters.numberOf(_minPrice.text) ?? 0,
          maxPrice: Formatters.numberOf(_maxPrice.text)!,
          minBedrooms: _propertyType.hasRooms ? _minBedrooms : 0,
        ),
      );
    });
    if (!isSaved || !mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _saved == null
              ? 'Talebiniz kaydedildi. Uyan ilan yayına alınınca bildirilecek.'
              : 'Talebiniz güncellendi.',
        ),
      ),
    );
    context.canPop() ? context.pop() : context.go(AppRoutes.requests);
  }

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityProvider>().isOnline;
    const gap = SizedBox(height: AppSpacing.lg);

    return FormPage(
      title: _saved == null ? 'Talep oluştur' : 'Talebi düzenle',
      formKey: formKey,
      error: error,
      banner: isOnline ? null : const OfflineBanner(),
      action: BusyButton(
        label: 'Kaydet',
        isBusy: context.watch<RequestFormProvider>().isBusy,
        onPressed: isOnline ? _save : null,
      ),
      children: [
        ChoiceField(
          label: 'İşlem türü',
          icon: Icons.sell_outlined,
          value: _transactionType,
          choices: {
            for (final type in TransactionType.values) type: type.label,
          },
          onChanged: (type) => _transactionType = type!,
        ),
        gap,
        ChoiceField(
          label: 'Mülk türü',
          icon: Icons.home_work_outlined,
          value: _propertyType,
          choices: {for (final type in PropertyType.values) type: type.label},
          onChanged: (type) => setState(() => _propertyType = type!),
        ),
        gap,
        LocationFields(
          cities: widget.data.cities,
          cityId: _cityId,
          districtId: _districtId,
          isCityRequired: true,
          isOptional: true,
          onChanged: (cityId, districtId) => setState(() {
            _cityId = cityId;
            _districtId = districtId;
          }),
        ),
        gap,
        NumberField.money(
          controller: _maxPrice,
          label: 'En yüksek fiyat',
          validator: (value) =>
              Validators.price(value) ??
              Validators.priceRange(
                Formatters.numberOf(_minPrice.text),
                Formatters.numberOf(value ?? ''),
              ),
        ),
        gap,
        NumberField.money(
          controller: _minPrice,
          label: 'En düşük fiyat (isteğe bağlı)',
          validator: (value) =>
              value == null || value.isEmpty ? null : Validators.price(value),
          textInputAction: TextInputAction.done,
        ),
        if (_propertyType.hasRooms) ...[
          gap,
          ChoiceField(
            label: 'En az oda sayısı',
            icon: Icons.bed_outlined,
            value: _minBedrooms,
            choices: {
              0: 'Fark etmez',
              for (var count = 1; count <= _maxBedrooms; count++)
                count: '$count oda',
            },
            onChanged: (count) => _minBedrooms = count!,
          ),
        ],
      ],
    );
  }
}
