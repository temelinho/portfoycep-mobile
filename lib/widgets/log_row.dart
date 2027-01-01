import 'package:flutter/material.dart';

import '../core/utils/formatters.dart';
import '../models/activity_log.dart';
import '../models/property.dart';
import 'icon_box.dart';

/// FR-PRP-10: who, when, and the old and new value.
class LogRow extends StatelessWidget {
  const LogRow({super.key, required this.log, this.showsProperty = false});

  final ActivityLog log;

  /// Names the property when the list holds several.
  final bool showsProperty;

  static String _status(Object id) =>
      PropertyStatus.tryParse(id)?.label ?? '$id';

  @override
  Widget build(BuildContext context) {
    final text = switch (log) {
      ActivityLog(
        change: LoggedChange.price,
        oldValue: final int before,
        newValue: final int after,
      ) =>
        'Fiyat: ${Formatters.money(before)} → ${Formatters.money(after)}',
      ActivityLog(change: LoggedChange.agent) => 'Başka danışmana devredildi',
      _ => 'Durum: ${_status(log.oldValue)} → ${_status(log.newValue)}',
    };
    final note = log.note;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const IconBox(Icons.history),
      title: Text(text),
      subtitle: Text(
        [
          '${log.actorName} · ${Formatters.shortDateTime(log.createdAt)}',
          if (showsProperty) 'İlan no ${log.propertyId}',
          ?note,
        ].join('\n'),
      ),
    );
  }
}
