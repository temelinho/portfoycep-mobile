import 'dart:async';

import '../core/state/result_page.dart';
import '../models/offer.dart';
import '../models/record_scope.dart';
import '../repositories/offer_repository.dart';
import 'paged_list.dart';
import 'record_changes.dart';

/// Offers of the signed-in user (SCR-14).
class OffersProvider extends PagedList<Offer> {
  OffersProvider({
    required OfferRepository offers,
    required RecordChanges changes,
    required RecordScope scope,
  }) : this._(offers, changes, scope, _Selection());

  OffersProvider._(
    OfferRepository offers,
    RecordChanges changes,
    RecordScope scope,
    this._selection,
  ) : super(
        (after) =>
            offers.list(scope, isOpen: !_selection.isClosed, after: after),
        changes: changes.of({RecordKind.offer, RecordKind.property}),
      );

  final _Selection _selection;

  bool get isClosed => _selection.isClosed;

  void show({required bool isClosed}) {
    if (isClosed == _selection.isClosed) return;
    _selection.isClosed = isClosed;
    unawaited(reload());
  }
}

/// Read by the list each time it starts over.
class _Selection {
  bool isClosed = false;
}

/// The last three open offers on the home page.
class OpenOffersProvider extends PagedList<Offer> {
  OpenOffersProvider({
    required OfferRepository offers,
    required RecordChanges changes,
    required RecordScope scope,
  }) : super(
         (_) async => ResultPage(
           (await offers.list(scope, isOpen: true)).items.take(3).toList(),
         ),
         changes: changes.of({
           RecordKind.offer,
           RecordKind.property,
           RecordKind.home,
         }),
       );
}
