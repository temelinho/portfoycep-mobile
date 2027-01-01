import '../core/state/result_page.dart';
import '../models/customer_request.dart';
import '../models/property.dart';
import '../repositories/property_repository.dart';
import '../repositories/request_repository.dart';
import '../services/connectivity_service.dart';
import 'paged_list.dart';
import 'record_changes.dart';
import 'single_operation.dart';

/// Open requests of a customer (SCR-19).
class RequestsProvider extends PagedList<CustomerRequest> with SingleOperation {
  RequestsProvider({
    required this._requests,
    required this._connectivity,
    required this._changes,
    required String customerId,
  }) : super(
         (_) async => ResultPage(await _requests.mine(customerId)),
         changes: _changes.of({RecordKind.request}),
       );

  final RequestRepository _requests;
  final ConnectivityService _connectivity;
  final RecordChanges _changes;

  Future<void> changeStatus(CustomerRequest request, RequestStatus status) =>
      runOnce(() async {
        await _connectivity.ensureOnline();
        await _requests.changeStatus(request.id, status);
        _changes.report(RecordKind.request);
      });
}

/// Published properties that fit a request (SCR-21).
class RequestMatchesProvider extends PagedList<Property> {
  RequestMatchesProvider({
    required RequestRepository requests,
    required PropertyRepository properties,
    required String requestId,
  }) : super(
         (after) async => properties.search(
           (await requests.read(requestId)).content.filter,
           after: after,
         ),
       );
}

/// Active requests that a property fits (SCR-22).
class PropertyRequestsProvider extends PagedList<CustomerRequest> {
  PropertyRequestsProvider({
    required RequestRepository requests,
    required PropertyRepository properties,
    required String propertyId,
  }) : super(
         (_) async => ResultPage(
           await requests.matching((await properties.read(propertyId)).content),
         ),
       );
}
