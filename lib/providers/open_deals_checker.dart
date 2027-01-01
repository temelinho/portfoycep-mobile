import '../core/errors/app_exception.dart';
import '../models/record_scope.dart';
import '../repositories/appointment_repository.dart';
import '../repositories/offer_repository.dart';
import '../repositories/request_repository.dart';

/// BR-18: A customer with an open deal can neither found an office nor accept
/// an invitation. Security Rules cannot query, so only the app checks this.
class OpenDealsChecker {
  const OpenDealsChecker({
    required this._appointments,
    required this._offers,
    required this._requests,
  });

  final AppointmentRepository _appointments;
  final OfferRepository _offers;
  final RequestRepository _requests;

  /// Such as `1 yaklaşan randevu`.
  Future<List<String>> openDealsOf(String uid) async {
    final scope = RecordScope([
      {'customerId': uid},
    ]);
    final appointments = (await _appointments.upcoming(scope)).items.length;
    final offers = (await _offers.list(scope, isOpen: true)).items.length;
    final requests = (await _requests.mine(uid)).length;
    return [
      if (appointments > 0) '$appointments yaklaşan randevu',
      if (offers > 0) '$offers açık teklif',
      if (requests > 0) '$requests açık talep',
    ];
  }

  Future<void> ensureNone(String uid) async {
    final deals = await openDealsOf(uid);
    if (deals.isEmpty) return;
    throw AppException.rule(
      'Önce açık işlemlerinizi sonlandırın: ${deals.join(', ')}.',
    );
  }
}
