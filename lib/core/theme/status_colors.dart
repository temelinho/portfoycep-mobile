import 'package:flutter/material.dart';

/// Meaning of a status label. Records map their own statuses to a tone.
enum StatusTone {
  positive(Icons.check_circle),
  pending(Icons.schedule),
  closed(Icons.flag),
  negative(Icons.cancel),
  neutral(Icons.remove_circle);

  const StatusTone(this.icon);

  final IconData icon;
}

@immutable
class TonePair {
  const TonePair(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static TonePair lerp(TonePair a, TonePair b, double t) => TonePair(
    Color.lerp(a.background, b.background, t)!,
    Color.lerp(a.foreground, b.foreground, t)!,
  );
}

@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors(this._pairs);

  static const light = StatusColors({
    StatusTone.positive: TonePair(Color(0xFFDDF3E4), Color(0xFF1B5E35)),
    StatusTone.pending: TonePair(Color(0xFFFFEFCC), Color(0xFF7A4B00)),
    StatusTone.closed: TonePair(Color(0xFFDCEBFA), Color(0xFF1B4F82)),
    StatusTone.negative: TonePair(Color(0xFFFBE1DF), Color(0xFF9B1C1C)),
    StatusTone.neutral: TonePair(Color(0xFFE6EBEC), Color(0xFF43525A)),
  });

  static const dark = StatusColors({
    StatusTone.positive: TonePair(Color(0xFF17402A), Color(0xFFA8E5BD)),
    StatusTone.pending: TonePair(Color(0xFF4A3200), Color(0xFFFFD98A)),
    StatusTone.closed: TonePair(Color(0xFF153A5E), Color(0xFFB5D7F7)),
    StatusTone.negative: TonePair(Color(0xFF5C1A18), Color(0xFFFFC9C4)),
    StatusTone.neutral: TonePair(Color(0xFF2D383C), Color(0xFFC3CFD3)),
  });

  final Map<StatusTone, TonePair> _pairs;

  TonePair of(StatusTone tone) => _pairs[tone]!;

  @override
  StatusColors copyWith({Map<StatusTone, TonePair>? pairs}) =>
      StatusColors({..._pairs, ...?pairs});

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors({
      for (final tone in StatusTone.values)
        tone: TonePair.lerp(of(tone), other.of(tone), t),
    });
  }
}
