import 'package:flutter/material.dart';

enum VegetableVariant { hero, healthy, spot, hole, result }

class BokChoyArt extends StatelessWidget {
  const BokChoyArt({super.key, required this.variant, this.defectScale = 1});

  final VegetableVariant variant;
  final double defectScale;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: BokChoyPainter(variant: variant, defectScale: defectScale),
    );
  }
}

class BokChoyPainter extends CustomPainter {
  BokChoyPainter({required this.variant, required this.defectScale});

  final VegetableVariant variant;
  final double defectScale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * .58);
    final scale = size.shortestSide / 230;
    canvas.scale(scale);

    _drawLeaf(canvas, const Offset(-48, -72), 88, 178, -22);
    _drawLeaf(canvas, const Offset(0, -88), 98, 196, 0);
    _drawLeaf(canvas, const Offset(50, -70), 86, 174, 22);
    _drawLeaf(canvas, const Offset(-72, 8), 70, 130, -42);
    _drawLeaf(canvas, const Offset(72, 0), 70, 134, 40);

    _drawStem(canvas, const Offset(-33, 48), -12);
    _drawStem(canvas, const Offset(0, 48), 0);
    _drawStem(canvas, const Offset(33, 48), 12);
    _drawBase(canvas);

    if (variant == VegetableVariant.spot ||
        variant == VegetableVariant.result) {
      _drawSpot(canvas, const Offset(-51, -62), 1.05 * defectScale);
      _drawSpot(canvas, const Offset(-78, 28), .78 * defectScale);
    }
    if (variant == VegetableVariant.hole ||
        variant == VegetableVariant.result) {
      _drawHole(canvas, const Offset(68, -6), 1.05 * defectScale);
    }

    canvas.restore();
  }

  void _drawLeaf(
    Canvas canvas,
    Offset center,
    double width,
    double height,
    double rotation,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * 3.14159 / 180);

    final path = Path()
      ..moveTo(0, height / 2)
      ..cubicTo(
        -width * .72,
        height * .08,
        -width * .52,
        -height * .42,
        0,
        -height / 2,
      )
      ..cubicTo(
        width * .52,
        -height * .42,
        width * .72,
        height * .08,
        0,
        height / 2,
      )
      ..close();

    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF86C954), Color(0xFF217D26), Color(0xFF73BA3F)],
      ).createShader(Rect.fromLTWH(-width, -height / 2, width * 2, height));

    canvas.drawPath(path, fill);
    canvas.drawPath(path, Paint()..color = Colors.black.withValues(alpha: .05));

    final vein = Paint()
      ..color = const Color(0xFFD5F0A7).withValues(alpha: .9)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset.zero.translate(0, height / 2 - 8),
      Offset(0, -height / 2 + 14),
      vein,
    );

    final sideVein = Paint()
      ..color = const Color(0xFFC3E58E).withValues(alpha: .45)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 6; i++) {
      final y = height / 2 - 26 - (i * height / 7);
      canvas.drawLine(Offset(0, y), Offset(-width * .32, y - 22), sideVein);
      canvas.drawLine(Offset(0, y), Offset(width * .32, y - 22), sideVein);
    }

    canvas.restore();
  }

  void _drawStem(Canvas canvas, Offset base, double lean) {
    final path = Path()
      ..moveTo(base.dx - 18, base.dy + 42)
      ..cubicTo(
        base.dx - 12 + lean,
        base.dy - 20,
        base.dx - 10 + lean,
        base.dy - 94,
        base.dx - 4 + lean,
        base.dy - 142,
      )
      ..cubicTo(
        base.dx + 8 + lean,
        base.dy - 98,
        base.dx + 14 + lean,
        base.dy - 18,
        base.dx + 20,
        base.dy + 42,
      )
      ..close();
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFFEEF8B8), Color(0xFFBCE66F), Color(0xFFF8F9CA)],
      ).createShader(Rect.fromLTWH(base.dx - 22, base.dy - 150, 44, 198));
    canvas.drawPath(path, paint);
  }

  void _drawBase(Canvas canvas) {
    final path = Path()
      ..moveTo(-58, 88)
      ..cubicTo(-36, 112, 38, 112, 58, 88)
      ..cubicTo(48, 72, -48, 72, -58, 88)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFDDF29F));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB8D86F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawSpot(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF5F3E20).withValues(alpha: .92),
          const Color(0xFF9C6E21).withValues(alpha: .75),
          const Color(0xFFDBA531).withValues(alpha: .28),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 25 * scale));
    canvas.drawCircle(center, 24 * scale, paint);
    canvas.drawCircle(
      center.translate(5 * scale, -6 * scale),
      12 * scale,
      Paint()..color = const Color(0xFF4B3321).withValues(alpha: .45),
    );
  }

  void _drawHole(Canvas canvas, Offset center, double scale) {
    final shadow = Paint()
      ..color = const Color(0xFF71451D).withValues(alpha: .65);
    final hole = Paint()..color = const Color(0xFFECE6A1);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 38 * scale, height: 58 * scale),
      shadow,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(3, -1),
        width: 25 * scale,
        height: 45 * scale,
      ),
      hole,
    );
    canvas.drawCircle(
      center.translate(-18 * scale, -19 * scale),
      10 * scale,
      shadow,
    );
  }

  @override
  bool shouldRepaint(covariant BokChoyPainter oldDelegate) {
    return oldDelegate.variant != variant ||
        oldDelegate.defectScale != defectScale;
  }
}
