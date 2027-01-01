import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_dimens.dart';
import '../../models/property.dart';
import '../../models/property_filter.dart';
import '../../providers/search_provider.dart';
import '../../widgets/property_card.dart';
import '../shared/list_page.dart';
import 'filter_sheet.dart';

/// SCR-06.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final filter = search.filter;

    return ListPage(
      title: 'İlan ara',
      list: search,
      emptyMessage: filter.isEmpty
          ? 'Henüz yayında ilan yok.'
          : 'Bu filtrelere uyan ilan yok.',
      emptyIcon: Icons.search_off,
      emptyActionLabel: filter.isEmpty ? null : 'Filtreleri temizle',
      onEmptyAction: filter.isEmpty
          ? null
          : () => search.apply(PropertyFilter(sort: filter.sort)),
      filter: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [_NumberSearch(), _QuickFilters()],
      ),
      itemBuilder: (context, property) => PropertyCard(
        property: property,
        onTap: () => context.push(AppRoutes.propertyPath(property.id)),
      ),
    );
  }
}

/// Opens a property by its number (FR-SRC-05).
class _NumberSearch extends StatefulWidget {
  const _NumberSearch();

  @override
  State<_NumberSearch> createState() => _NumberSearchState();
}

class _NumberSearchState extends State<_NumberSearch> {
  static const _length = 8;

  final _number = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _open() {
    final number = _number.text;
    final isComplete = number.length == _length;
    setState(
      () => _error = isComplete ? null : 'İlan numarası $_length hanelidir.',
    );
    if (!isComplete) return;
    FocusScope.of(context).unfocus();
    context.push(AppRoutes.propertyPath(number));
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _number,
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.search,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(_length),
    ],
    decoration: InputDecoration(
      labelText: 'İlan numarası',
      errorText: _error,
      prefixIcon: const Icon(Icons.tag),
      suffixIcon: IconButton(
        tooltip: 'İlanı aç',
        icon: const Icon(Icons.search),
        onPressed: _open,
      ),
    ),
    onSubmitted: (_) => _open(),
  );
}

class _QuickFilters extends StatelessWidget {
  const _QuickFilters();

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final filter = search.filter;

    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          avatar: const Icon(Icons.tune),
          label: Text(
            filter.isEmpty ? 'Filtrele' : 'Filtrele (${filter.count})',
          ),
          onPressed: () async {
            final chosen = await FilterSheet.show(context, filter);
            if (chosen != null) search.apply(chosen);
          },
        ),
        for (final type in TransactionType.values)
          FilterChip(
            label: Text(type.label),
            selected: filter.transactionType == type,
            onSelected: (isSelected) => search.apply(
              filter.withTransactionType(isSelected ? type : null),
            ),
          ),
      ],
    );
  }
}
