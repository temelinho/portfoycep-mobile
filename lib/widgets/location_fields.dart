import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../models/city.dart';

/// City and district choice. Changing the city clears the district.
class LocationFields extends StatelessWidget {
  const LocationFields({
    super.key,
    required this.cities,
    required this.cityId,
    required this.districtId,
    required this.onChanged,
    this.isOptional = false,
    bool? isCityRequired,
  }) : isCityRequired = isCityRequired ?? !isOptional;

  final List<City> cities;
  final String? cityId;
  final String? districtId;
  final void Function(String? cityId, String? districtId) onChanged;

  /// Lets a filter include every city or district.
  final bool isOptional;

  /// A request names a city, but may include every district.
  final bool isCityRequired;

  @override
  Widget build(BuildContext context) {
    final districts =
        cities.where((city) => city.id == cityId).firstOrNull?.districts ??
        const <District>[];

    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const ValueKey('city'),
          initialValue: cityId,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          menuMaxHeight: _menuMaxHeight,
          decoration: const InputDecoration(
            labelText: 'İl',
            prefixIcon: Icon(Icons.location_city_outlined),
          ),
          items: [
            if (!isCityRequired) const DropdownMenuItem(child: Text('Tümü')),
            for (final city in cities)
              DropdownMenuItem(value: city.id, child: Text(city.name)),
          ],
          validator: (id) => id == null && isCityRequired ? 'İl seçin.' : null,
          onChanged: (id) {
            if (id != cityId) onChanged(id, null);
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        DropdownButtonFormField<String>(
          // A new field for each city, because it keeps its own value.
          key: ValueKey('district-$cityId'),
          initialValue: districtId,
          isExpanded: true,
          style: Theme.of(context).textTheme.bodyLarge,
          menuMaxHeight: _menuMaxHeight,
          decoration: const InputDecoration(
            labelText: 'İlçe',
            prefixIcon: Icon(Icons.map_outlined),
          ),
          disabledHint: const Text('Önce il seçin'),
          items: [
            if (isOptional) const DropdownMenuItem(child: Text('Tümü')),
            for (final district in districts)
              DropdownMenuItem(value: district.id, child: Text(district.name)),
          ],
          validator: (id) => id == null && !isOptional ? 'İlçe seçin.' : null,
          onChanged: districts.isEmpty ? null : (id) => onChanged(cityId, id),
        ),
      ],
    );
  }

  static const _menuMaxHeight = 400.0;
}
