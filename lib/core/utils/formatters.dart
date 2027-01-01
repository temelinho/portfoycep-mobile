import 'package:intl/intl.dart';

/// Display formats from docs/05-ui-ux-guidelines.md, section 9.
abstract final class Formatters {
  static const _locale = 'tr_TR';

  /// Turkey has used UTC+3 all year since 2016 (AR-23).
  static const _turkeyOffset = Duration(hours: 3);

  static String money(int amount) => '${grouped(amount)} TL';

  static String monthlyRent(int amount) => '${money(amount)} / ay';

  static String area(int squareMeters) => '${grouped(squareMeters)} m²';

  /// `22 Aralık 2026 Salı`
  static String longDate(DateTime time) =>
      DateFormat('d MMMM y EEEE', _locale).format(toTurkeyTime(time));

  /// `22 Ara 14.00`
  static String shortDateTime(DateTime time) =>
      DateFormat('d MMM HH.mm', _locale).format(toTurkeyTime(time));

  /// `05321234567` becomes `0532 123 45 67`. Other input is returned as is.
  static String phone(String value) {
    final digits = digitsOf(value);
    if (digits.length != 11) return value;
    return '${digits.substring(0, 4)} ${digits.substring(4, 7)} '
        '${digits.substring(7, 9)} ${digits.substring(9)}';
  }

  static String digitsOf(String value) =>
      value.replaceAll(RegExp('[^0-9]'), '');

  /// Wall clock time in Turkey, whatever the time zone of the device is.
  static DateTime toTurkeyTime(DateTime time) =>
      time.toUtc().add(_turkeyOffset);

  /// The moment when clocks in Turkey show this time.
  static DateTime fromTurkeyTime(int year, int month, int day) =>
      DateTime.utc(year, month, day).subtract(_turkeyOffset);

  /// `14.00`
  static String hour(DateTime time) =>
      DateFormat('HH.mm', _locale).format(toTurkeyTime(time));

  /// `Sal`, `22 Ara`
  static (String, String) shortDay(DateTime time) {
    final day = toTurkeyTime(time);
    return (
      DateFormat('EEE', _locale).format(day),
      DateFormat('d MMM', _locale).format(day),
    );
  }

  /// The number in a field that groups its digits.
  static int? numberOf(String value) => int.tryParse(digitsOf(value));

  static String grouped(int value) =>
      NumberFormat.decimalPattern(_locale).format(value);
}
