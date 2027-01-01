import 'package:flutter/material.dart';

/// A roof over a phone: the portfolio of an office in the pocket. Drawn here
/// instead of using a picture, so that it follows the theme and stays sharp.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(roof: colors.primary, phone: colors.onSurface),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.roof, required this.phone});

  final Color roof;
  final Color phone;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 40);
    canvas
      ..drawPath(
        Path()
          ..moveTo(5, 15.5)
          ..lineTo(20, 3.8)
          ..lineTo(35, 15.5),
        Paint()
          ..color = roof
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        Path()
          ..moveTo(26.8, 9)
          ..lineTo(26.8, 4.8)
          ..quadraticBezierTo(26.8, 4, 27.6, 4)
          ..lineTo(30.1, 4)
          ..quadraticBezierTo(30.9, 4, 30.9, 4.8)
          ..lineTo(30.9, 12)
          ..close(),
        Paint()..color = roof,
      )
      // The screen, the speaker and the button are holes in the phone.
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRRect(_rounded(12.2, 12.8, 27.8, 38, 2.4))
          ..addRRect(_rounded(14.3, 16.4, 25.7, 33.8, 0.6))
          ..addRRect(_rounded(18, 14.1, 22, 14.9, 0.4))
          ..addRRect(_rounded(18.2, 35.4, 21.8, 36.7, 0.65)),
        Paint()..color = phone,
      );
  }

  static RRect _rounded(double l, double t, double r, double b, double radius) {
    return RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.roof != roof || old.phone != phone;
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
