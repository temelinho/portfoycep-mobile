import 'formatters.dart';

/// Start times of appointments, in Turkey time (BR-07, BR-08, K51).
abstract final class AppointmentTimes {
  static const _hours = [9, 10, 11, 12, 13, 14, 15, 16, 17];
  static const _earliest = Duration(hours: 2);
  static const _latest = Duration(days: 30);

  /// Midnights in Turkey, from today to the last possible day.
  static List<DateTime> days(DateTime now) {
    final today = Formatters.toTurkeyTime(now);
    return [
      for (var i = 0; i <= _latest.inDays; i++)
        Formatters.fromTurkeyTime(today.year, today.month, today.day + i),
    ];
  }

  static List<DateTime> startsOf(DateTime day) => [
    for (final hour in _hours) day.add(Duration(hours: hour)),
  ];

  static bool isOpen(DateTime start, DateTime now) =>
      !start.isBefore(now.add(_earliest)) && !start.isAfter(now.add(_latest));

  /// Part of the lock id: hours since 1970.
  static int hourOf(DateTime start) =>
      start.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour;
}
