import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:portfoycep/core/utils/appointment_times.dart';
import 'package:portfoycep/core/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  // 22.30 UTC is 01.30 of the next day in Turkey.
  final now = DateTime.utc(2026, 12, 21, 22, 30);

  test('AR-23: günler Türkiye saatine göredir', () {
    final days = AppointmentTimes.days(now);
    expect(days, hasLength(31));
    expect(Formatters.longDate(days.first), '22 Aralık 2026 Salı');
    expect(Formatters.shortDay(days.first), ('Sal', '22 Ara'));
    expect(Formatters.longDate(days.last), '21 Ocak 2027 Perşembe');
  });

  test('BR-07: 09.00 - 17.00 arası tam saatler', () {
    final starts = AppointmentTimes.startsOf(AppointmentTimes.days(now).first);
    expect(
      [for (final start in starts) Formatters.hour(start)],
      [
        '09.00', '10.00', '11.00', '12.00', '13.00', //
        '14.00', '15.00', '16.00', '17.00',
      ],
    );
  });

  test('BR-08: en erken 2 saat, en geç 30 gün', () {
    final start = DateTime.utc(2026, 12, 22, 11);
    for (final (now, isOpen) in [
      (DateTime.utc(2026, 12, 22, 9), true),
      (DateTime.utc(2026, 12, 22, 9, 1), false),
      (DateTime.utc(2026, 11, 22, 11), true),
      (DateTime.utc(2026, 11, 22, 10), false),
    ]) {
      expect(AppointmentTimes.isOpen(start, now), isOpen, reason: '$now');
    }
  });
}
