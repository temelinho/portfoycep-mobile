import 'dart:async';

import '../core/state/result_page.dart';
import '../models/property.dart';
import '../models/property_filter.dart';
import '../repositories/property_repository.dart';
import 'paged_list.dart';
import 'record_changes.dart';

/// Published properties of every office (SCR-06).
class SearchProvider extends PagedList<Property> {
  SearchProvider({
    required PropertyRepository properties,
    required RecordChanges changes,
  }) : this._(properties, changes, _Selection());

  SearchProvider._(
    PropertyRepository properties,
    RecordChanges changes,
    this._selection,
  ) : super(
        (after) => properties.search(_selection.filter, after: after),
        changes: changes.of({RecordKind.property}),
      );

  final _Selection _selection;

  PropertyFilter get filter => _selection.filter;

  void apply(PropertyFilter filter) {
    if (filter == _selection.filter) return;
    _selection.filter = filter;
    unawaited(reload());
  }
}

/// Read by the list each time it starts over.
class _Selection {
  PropertyFilter filter = const PropertyFilter();
}

/// The newest properties on the home page.
class LatestPropertiesProvider extends PagedList<Property> {
  LatestPropertiesProvider({
    required PropertyRepository properties,
    required RecordChanges changes,
  }) : super(
         (_) async => ResultPage(await properties.latest()),
         changes: changes.of({RecordKind.property, RecordKind.home}),
       );
}
