import '../../models/property.dart';
import '../../providers/property_deals.dart';

/// Tells what closing a property does, such as "İlan satıldı olacak ve
/// yayından kalkacak. 3 açık teklif reddedilecek, 2 randevu iptal edilecek."
String closingText(Property property, OpenDealCounts others) {
  final status = property.content.transactionType.closedStatus.label
      .toLowerCase();
  final results = [
    if (others.offers > 0) '${others.offers} açık teklif reddedilecek',
    if (others.appointments > 0)
      '${others.appointments} randevu iptal edilecek',
  ];
  return [
    'İlan $status olacak ve yayından kalkacak.',
    if (results.isNotEmpty) '${results.join(', ')}.',
  ].join(' ');
}
