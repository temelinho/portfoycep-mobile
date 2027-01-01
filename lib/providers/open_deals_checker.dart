import '../core/errors/app_exception.dart';
import '../models/record_scope.dart';
import '../repositories/appointment_repository.dart';

/// BR-18: A customer with an open deal can neither found an office nor accept
/// an invitation. Security Rules cannot query, so only the app checks this.
class OpenDealsChecker {
  const OpenDealsChecker({required this._appointments});

  final AppointmentRepository _appointments;

  /// Such as `1 yaklaşan randevu`. The offer and request modules add their
  /// own queries here.
  Future<List<String>> openDealsOf(String uid) async {
    final scope = RecordScope([
      {'customerId': uid},
    ]);
    final appointments = (await _appointments.upcoming(scope)).items.length;
    return [if (appointments > 0) '$appointments yaklaşan randevu'];
  }

  Future<void> ensureNone(String uid) async {
    final deals = await openDealsOf(uid);
    if (deals.isEmpty) return;
    throw AppException.rule(
      'Önce açık işlemlerinizi sonlandırın: ${deals.join(', ')}.',
    );
  }
}
