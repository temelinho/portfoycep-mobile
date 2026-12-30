import '../core/errors/app_exception.dart';

/// BR-18: A customer with an open deal can neither found an office nor accept
/// an invitation. Security Rules cannot query, so only the app checks this.
class OpenDealsChecker {
  const OpenDealsChecker();

  /// Such as `2 açık teklif`. The offer, appointment and request modules add
  /// their own queries here.
  Future<List<String>> openDealsOf(String uid) async => const [];

  Future<void> ensureNone(String uid) async {
    final deals = await openDealsOf(uid);
    if (deals.isEmpty) return;
    throw AppException.rule(
      'Önce açık işlemlerinizi sonlandırın: ${deals.join(', ')}.',
    );
  }
}
