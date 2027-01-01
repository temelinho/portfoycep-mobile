import 'package:flutter/foundation.dart';

import '../core/utils/formatters.dart';
import 'activity_log.dart';
import 'agent.dart';
import 'property.dart';

/// K68: Each period starts on the first day of a month in Turkey.
enum ReportPeriod {
  month('Bu ay'),
  quarter('Son 3 ay'),
  year('Bu yıl');

  const ReportPeriod(this.label);

  final String label;

  DateTime startAt(DateTime now) {
    final today = Formatters.toTurkeyTime(now);
    return switch (this) {
      month => Formatters.fromTurkeyTime(today.year, today.month, 1),
      quarter => Formatters.fromTurkeyTime(today.year, today.month - 2, 1),
      year => Formatters.fromTurkeyTime(today.year, 1, 1),
    };
  }
}

/// What was done in a period (K69).
@immutable
class PeriodNumbers {
  const PeriodNumbers({
    required this.appointments,
    required this.offers,
    required this.closed,
  });

  /// Completed visits.
  final int appointments;
  final int offers;

  /// Properties that were sold or rented.
  final int closed;
}

/// SCR-29.
@immutable
class Report {
  const Report({
    required this.properties,
    required this.numbers,
    this.agents = const [],
    this.logs = const [],
  });

  /// Now, whatever the period is (K67).
  final Map<PropertyStatus, int> properties;
  final PeriodNumbers numbers;

  /// Only for the office owner.
  final List<(Agent, PeriodNumbers)> agents;
  final List<ActivityLog> logs;

  int get openProperties => [
    for (final MapEntry(:key, :value) in properties.entries)
      if (key.isOpen) value,
  ].fold(0, (sum, count) => sum + count);
}
