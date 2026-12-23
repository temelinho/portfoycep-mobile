import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoycep/core/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  test('para ve alan 05 dokümanındaki biçimde yazılır', () {
    expect(Formatters.money(4250000), '4.250.000 TL');
    expect(Formatters.monthlyRent(18500), '18.500 TL / ay');
    expect(Formatters.area(145), '145 m²');
  });

  test('telefon gruplanır, eksik numara olduğu gibi kalır', () {
    expect(Formatters.phone('05321234567'), '0532 123 45 67');
    expect(Formatters.phone('0532 123 45 67'), '0532 123 45 67');
    expect(Formatters.phone('0532'), '0532');
  });

  test('AR-23: tarih Türkiye saatine göre gösterilir', () {
    final elevenUtc = DateTime.utc(2026, 12, 22, 11);
    expect(Formatters.longDate(elevenUtc), '22 Aralık 2026 Salı');
    expect(Formatters.shortDateTime(elevenUtc), '22 Ara 14.00');
    // Same instant given as local device time.
    expect(Formatters.shortDateTime(elevenUtc.toLocal()), '22 Ara 14.00');
  });

  test('AR-23: UTC akşamı Türkiye için ertesi gündür', () {
    expect(
      Formatters.shortDateTime(DateTime.utc(2026, 12, 31, 22)),
      '1 Oca 01.00',
    );
  });
}
