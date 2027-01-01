import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_dimens.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../models/property.dart';
import '../../models/property_filter.dart';
import '../../providers/location_provider.dart';
import '../../widgets/choice_field.dart';
import '../../widgets/form_sheet.dart';
import '../../widgets/location_fields.dart';
import '../../widgets/number_field.dart';
import '../../widgets/state_view.dart';

/// Returns the chosen filter, or null when the sheet is closed.
class FilterSheet extends StatefulWidget {
  const FilterSheet._(this.filter);

  final PropertyFilter filter;

  static Future<PropertyFilter?> show(
    BuildContext context,
    PropertyFilter filter,
  ) => showFormSheet<PropertyFilter>(
    context,
    builder: (_) => ChangeNotifierProvider(
      create: (context) => LocationProvider(context.read()),
      child: FilterSheet._(filter),
    ),
  );

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _minPrice = _controller(widget.filter.minPrice);
  late final _maxPrice = _controller(widget.filter.maxPrice);
  late final _minArea = _controller(widget.filter.minArea);

  late TransactionType? _transactionType = widget.filter.transactionType;
  late PropertyType? _propertyType = widget.filter.propertyType;
  late String? _cityId = widget.filter.cityId;
  late String? _districtId = widget.filter.districtId;
  late String? _roomLayout = widget.filter.roomLayout;
  late PropertySort _sort = widget.filter.sort;

  static TextEditingController _controller(int? value) => TextEditingController(
    text: value == null ? null : Formatters.grouped(value),
  );

  @override
  void dispose() {
    _minPrice.dispose();
    _maxPrice.dispose();
    _minArea.dispose();
    super.dispose();
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PropertyFilter(
        transactionType: _transactionType,
        propertyType: _propertyType,
        cityId: _cityId,
        districtId: _districtId,
        roomLayout: _propertyType?.hasRooms ?? true ? _roomLayout : null,
        minPrice: Formatters.numberOf(_minPrice.text),
        maxPrice: Formatters.numberOf(_maxPrice.text),
        minArea: Formatters.numberOf(_minArea.text),
        sort: _sort,
      ),
    );
  }

  static FormFieldValidator<String> _optional(
    FormFieldValidator<String> validator,
  ) =>
      (value) => value == null || value.isEmpty ? null : validator(value);

  @override
  Widget build(BuildContext context) {
    final locations = context.watch<LocationProvider>();
    const gap = SizedBox(height: AppSpacing.lg);

    return FormSheet(
      title: 'Filtrele',
      formKey: _formKey,
      action: Row(
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () =>
                  Navigator.of(context).pop(PropertyFilter(sort: _sort)),
              child: const Text('Temizle'),
            ),
          ),
          Expanded(
            child: FilledButton(onPressed: _apply, child: const Text('Uygula')),
          ),
        ],
      ),
      children: [
        ChoiceField(
          label: 'Sıralama',
          icon: Icons.sort,
          value: _sort,
          choices: {for (final sort in PropertySort.values) sort: sort.label},
          onChanged: (sort) => _sort = sort!,
        ),
        gap,
        ChoiceField(
          label: 'İşlem türü',
          icon: Icons.sell_outlined,
          value: _transactionType,
          choices: {
            null: 'Tümü',
            for (final type in TransactionType.values) type: type.label,
          },
          onChanged: (type) => _transactionType = type,
        ),
        gap,
        ChoiceField(
          label: 'Mülk türü',
          icon: Icons.home_work_outlined,
          value: _propertyType,
          choices: {
            null: 'Tümü',
            for (final type in PropertyType.values) type: type.label,
          },
          onChanged: (type) => setState(() => _propertyType = type),
        ),
        gap,
        StateView(
          state: locations.state,
          onRetry: locations.retry,
          emptyMessage: '',
          builder: (context, cities) => LocationFields(
            cities: cities,
            cityId: _cityId,
            districtId: _districtId,
            isOptional: true,
            onChanged: (cityId, districtId) => setState(() {
              _cityId = cityId;
              _districtId = districtId;
            }),
          ),
        ),
        gap,
        NumberField.money(
          controller: _minPrice,
          label: 'En düşük fiyat',
          validator: _optional(Validators.price),
        ),
        gap,
        NumberField.money(
          controller: _maxPrice,
          label: 'En yüksek fiyat',
          validator: (value) =>
              _optional(Validators.price)(value) ??
              Validators.priceRange(
                Formatters.numberOf(_minPrice.text),
                Formatters.numberOf(value ?? ''),
              ),
        ),
        if (_propertyType?.hasRooms ?? true) ...[
          gap,
          ChoiceField(
            label: 'Oda sayısı',
            icon: Icons.bed_outlined,
            value: _roomLayout,
            choices: {
              null: 'Tümü',
              for (final layout in RoomLayouts.all)
                layout: RoomLayouts.label(layout),
            },
            onChanged: (layout) => _roomLayout = layout,
          ),
        ],
        gap,
        NumberField.area(
          controller: _minArea,
          label: 'En küçük alan',
          validator: _optional(Validators.area),
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
