import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/theme/status_colors.dart';
import '../core/utils/formatters.dart';
import '../models/appointment.dart';
import 'status_chip.dart';

class AppointmentStatusChip extends StatelessWidget {
  const AppointmentStatusChip(this.appointment, {super.key});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    // K54
    if (appointment.isUnansweredAt(DateTime.now())) {
      return const StatusChip(tone: StatusTone.neutral, label: 'Yanıtlanmadı');
    }
    final status = appointment.status;
    return StatusChip(
      label: status.label,
      tone: switch (status) {
        AppointmentStatus.pending => StatusTone.pending,
        AppointmentStatus.approved => StatusTone.positive,
        AppointmentStatus.completed => StatusTone.closed,
        AppointmentStatus.rejected ||
        AppointmentStatus.cancelled => StatusTone.negative,
      },
    );
  }
}

/// Row of an appointment list, with its date on the left.
class AppointmentRow extends StatelessWidget {
  const AppointmentRow({
    super.key,
    required this.appointment,
    required this.onTap,
  });

  final Appointment appointment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final (weekday, date) = Formatters.shortDay(appointment.startAt);

    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 72),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      children: [
                        Text(
                          date,
                          style: text.titleSmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        Text(
                          '$weekday ${Formatters.hour(appointment.startAt)}',
                          style: text.bodySmall?.copyWith(
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.propertyTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppointmentStatusChip(appointment),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
