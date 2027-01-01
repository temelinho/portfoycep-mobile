import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/theme/avatar_colors.dart';

/// Profile photo, or the initials when there is none.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.fullName,
    required this.image,
    this.radius = 20,
  });

  final String fullName;
  final Uint8List? image;
  final double radius;

  static String initialsOf(String fullName) {
    final words = fullName.trim().split(RegExp(r'\s+'));
    return {words.first, words.last}.map(_initialOf).join();
  }

  /// Dart turns `i` into `I`; Turkish needs `İ`.
  static String _initialOf(String word) {
    final letter = word.characters.take(1).toString();
    return letter == 'i' ? 'İ' : letter.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AvatarColors.of(fullName);
    final image = this.image;

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.background,
      foregroundColor: colors.foreground,
      foregroundImage: image == null ? null : MemoryImage(image),
      child: Text(
        initialsOf(fullName),
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: radius * 0.66, fontWeight: FontWeight.w700),
      ),
    );
  }
}
