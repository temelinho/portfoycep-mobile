import 'package:flutter/material.dart';

import '../core/theme/status_colors.dart';
import '../models/property.dart';
import 'status_chip.dart';

class PropertyStatusChip extends StatelessWidget {
  const PropertyStatusChip(this.status, {super.key});

  final PropertyStatus status;

  @override
  Widget build(BuildContext context) => StatusChip(
    label: status.label,
    tone: switch (status) {
      PropertyStatus.published => StatusTone.positive,
      PropertyStatus.draft || PropertyStatus.passive => StatusTone.neutral,
      PropertyStatus.sold || PropertyStatus.rented => StatusTone.closed,
    },
  );
}
