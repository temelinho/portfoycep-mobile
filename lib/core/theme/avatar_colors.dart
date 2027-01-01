import 'package:flutter/painting.dart';

import 'status_colors.dart';

/// Gives every person one of these colours, always the same one, so that a
/// list of initials is easy to tell apart. Both themes use them.
abstract final class AvatarColors {
  static const all = [
    TonePair(Color(0xFFEBE2FB), Color(0xFF5B2EB1)),
    TonePair(Color(0xFFDFE9FB), Color(0xFF234F96)),
    TonePair(Color(0xFFFBE4EE), Color(0xFF93315F)),
    TonePair(Color(0xFFE0F2EA), Color(0xFF1D6547)),
    TonePair(Color(0xFFFDEEDD), Color(0xFF8A4F13)),
    TonePair(Color(0xFFE6E5EE), Color(0xFF444158)),
  ];

  /// Not `hashCode`, which may change from one start to the next.
  static TonePair of(String name) =>
      all[name.runes.fold(0, (sum, rune) => sum + rune) % all.length];
}
