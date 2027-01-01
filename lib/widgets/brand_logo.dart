import 'package:flutter/material.dart';

/// A house with a pocket. Drawn here, so that it follows the theme.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(house: colors.onSurface, pocket: colors.primary),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.house, required this.pocket});

  final Color house;
  final Color pocket;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    canvas
      ..drawPath(
        Path()
          ..moveTo(4, 17.5)
          ..lineTo(20, 4)
          ..lineTo(36, 17.5)
          ..lineTo(36, 32)
          ..quadraticBezierTo(36, 36, 32, 36)
          ..lineTo(8, 36)
          ..quadraticBezierTo(4, 36, 4, 32)
          ..close(),
        Paint()..color = house,
      )
      ..drawPath(
        Path()
          ..moveTo(12, 19.5)
          ..lineTo(28, 19.5)
          ..lineTo(28, 23.5)
          ..arcToPoint(const Offset(12, 23.5), radius: const Radius.circular(8))
          ..close(),
        Paint()..color = pocket,
      );
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.house != house || old.pocket != pocket;
}

/// The mark with the name of the app.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandMark(size: 28),
        const SizedBox(width: 8),
        Text('PortföyCep', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
