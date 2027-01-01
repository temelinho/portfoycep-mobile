import 'dart:async';

import '../core/state/result_page.dart';
import '../models/portfolio_scope.dart';
import '../models/property.dart';
import '../repositories/property_repository.dart';
import 'paged_list.dart';
import 'record_changes.dart';

/// Tabs of the portfolio. [id] is in the address of the page.
enum PortfolioGroup {
  published('yayinda', 'Yayında', {PropertyStatus.published}),
  draft('taslak', 'Taslak', {PropertyStatus.draft}),
  passive('pasif', 'Pasif', {PropertyStatus.passive}),
  closed('kapanan', 'Kapanan', {PropertyStatus.sold, PropertyStatus.rented});

  const PortfolioGroup(this.id, this.label, this.statuses);

  final String id;
  final String label;
  final Set<PropertyStatus> statuses;

  static PortfolioGroup parse(String? id) => values.firstWhere(
    (group) => group.id == id,
    orElse: () => PortfolioGroup.published,
  );
}

/// Properties of an office or of one agent (SCR-09).
class PortfolioProvider extends PagedList<Property> {
  PortfolioProvider({
    required PropertyRepository properties,
    required RecordChanges changes,
    required PortfolioScope scope,
    PortfolioGroup group = PortfolioGroup.published,
  }) : this._(properties, changes, scope, _Selection(group));

  PortfolioProvider._(
    PropertyRepository properties,
    RecordChanges changes,
    PortfolioScope scope,
    this._selection,
  ) : super(
        (after) => properties.portfolio(
          scope,
          statuses: _selection.group.statuses,
          after: after,
        ),
        changes: changes.of({RecordKind.property}),
      );

  final _Selection _selection;

  PortfolioGroup get group => _selection.group;

  void select(PortfolioGroup group) {
    if (group == _selection.group) return;
    _selection.group = group;
    unawaited(reload());
  }
}

/// Read by the list each time it starts over.
class _Selection {
  _Selection(this.group);

  PortfolioGroup group;
}

/// Properties of the records that are linked to a property owner
/// (FR-PRP-08).
class OwnedPropertiesProvider extends PagedList<Property> {
  OwnedPropertiesProvider({
    required PropertyRepository properties,
    required List<String> ownerIds,
  }) : super((_) async => ResultPage(await properties.ofOwner(ownerIds)));
}
