import 'package:flutter/material.dart';

import '../core/theme/app_dimens.dart';
import '../core/theme/status_colors.dart';

/// Shown at the top of the screen while there is no connection (NFR-05).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<StatusColors>()!.of(StatusTone.pending);

    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: colors.background,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(Icons.wifi_off, size: 20, color: colors.foreground),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'İnternet bağlantısı yok. Son yüklenen bilgiler gösteriliyor.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
