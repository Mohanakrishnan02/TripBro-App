import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';

/// Unique BroBot mark — ink shield with coral "B" spark (not a stock robot icon).
class BroBotMark extends StatelessWidget {
  final double size;
  const BroBotMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BroBotPainter()),
    );
  }
}

class _BroBotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final ink = Paint()..color = Brand.ink;
    final teal = Paint()..color = Brand.teal;
    final coral = Paint()..color = Brand.coral;
    final white = Paint()..color = Colors.white;

    final r = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, w * 0.12, w * 0.84, w * 0.76), Radius.circular(w * 0.22));
    canvas.drawRRect(r, ink);

    // Antenna
    canvas.drawCircle(Offset(w * 0.5, w * 0.1), w * 0.06, coral);
    canvas.drawRect(Rect.fromCenter(center: Offset(w * 0.5, w * 0.18), width: w * 0.04, height: w * 0.1), coral);

    // Eyes
    canvas.drawCircle(Offset(w * 0.35, w * 0.42), w * 0.08, white);
    canvas.drawCircle(Offset(w * 0.65, w * 0.42), w * 0.08, white);
    canvas.drawCircle(Offset(w * 0.35, w * 0.42), w * 0.035, teal);
    canvas.drawCircle(Offset(w * 0.65, w * 0.42), w * 0.035, teal);

    // Smile
    final smile = Path()
      ..moveTo(w * 0.32, w * 0.58)
      ..quadraticBezierTo(w * 0.5, w * 0.72, w * 0.68, w * 0.58);
    canvas.drawPath(
      smile,
      Paint()
        ..color = Brand.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06
        ..strokeCap = StrokeCap.round,
    );

    // "B" badge
    final badge = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.68, w * 0.62, w * 0.26, w * 0.26), Radius.circular(w * 0.08));
    canvas.drawRRect(badge, coral);
    final tp = TextPainter(
      text: TextSpan(text: 'B', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: w * 0.16)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w * 0.74, w * 0.66));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
