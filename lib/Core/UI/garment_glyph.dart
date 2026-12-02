import 'package:flutter/material.dart';

import '../Theme/tokens.dart';

/// The garment shapes TailorPro draws. Each is a single line drawing on a
/// 24-unit grid, in one stroke weight, so a shirt, a kurta and a blouse sit
/// together like one icon family.
enum GarmentShape { shirt, kurta, blouse, trouser, pyjama, dress, coat, saree, other }

GarmentShape garmentShapeFor(String name) {
  final n = name.trim().toLowerCase();
  bool has(List<String> words) => words.any(n.contains);
  if (has(['kurti', 'kurta', 'kameez'])) return GarmentShape.kurta;
  if (has(['blouse'])) return GarmentShape.blouse;
  if (has(['shirt'])) return GarmentShape.shirt;
  if (has(['pyjama', 'pajama', 'salwar'])) return GarmentShape.pyjama;
  if (has(['pant', 'trouser', 'jeans'])) return GarmentShape.trouser;
  if (has(['saree', 'sari'])) return GarmentShape.saree;
  if (has(['sherwani', 'jacket', 'coat', 'blazer', 'waistcoat'])) return GarmentShape.coat;
  if (has(['suit', 'dress', 'frock', 'lehenga', 'skirt', 'gown'])) return GarmentShape.dress;
  return GarmentShape.other;
}

class GarmentGlyph extends StatelessWidget {
  const GarmentGlyph(this.name, {super.key, this.size = 24, this.color = TpColors.ink, this.strokeWidth = 1.6});

  final String name;
  final double size;
  final Color color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _GarmentPainter(garmentShapeFor(name), color, strokeWidth),
      ),
    );
  }
}

class _GarmentPainter extends CustomPainter {
  _GarmentPainter(this.shape, this.color, this.stroke);

  final GarmentShape shape;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    canvas.scale(k);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke / k // canvas is scaled by k; keep the line `stroke` px wide
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    Path poly(List<double> xy, {bool close = true}) {
      final path = Path()..moveTo(xy[0], xy[1]);
      for (var i = 2; i < xy.length; i += 2) {
        path.lineTo(xy[i], xy[i + 1]);
      }
      if (close) path.close();
      return path;
    }

    void line(double x1, double y1, double x2, double y2) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), p);

    switch (shape) {
      case GarmentShape.shirt:
        canvas.drawPath(poly([8, 3, 12, 6, 16, 3, 21, 6.5, 19, 10.5, 17, 9.5, 17, 21, 7, 21, 7, 9.5, 5, 10.5, 3, 6.5]), p);
        line(12, 6, 12, 21);
        line(8, 3, 10, 7.5);
        line(16, 3, 14, 7.5);
      case GarmentShape.kurta:
        canvas.drawPath(poly([8.5, 2.5, 12, 4.5, 15.5, 2.5, 20, 6, 18.5, 11, 16.8, 10.4, 17.5, 22, 6.5, 22, 7.2, 10.4, 5.5, 11, 4, 6]), p);
        line(12, 4.5, 12, 9.5);
        line(6.8, 17, 8.5, 22);
        line(17.2, 17, 15.5, 22);
      case GarmentShape.blouse:
        canvas.drawPath(poly([8.5, 5, 12, 9, 15.5, 5, 20, 8, 18.2, 11.5, 16.8, 10.8, 17, 18, 7, 18, 7.2, 10.8, 5.8, 11.5, 4, 8]), p);
        line(7, 15.5, 17, 15.5);
      case GarmentShape.trouser:
        canvas.drawPath(poly([7, 3, 17, 3, 18, 21, 13.5, 21, 12, 9, 10.5, 21, 6, 21]), p);
        line(7.1, 5.6, 16.9, 5.6);
      case GarmentShape.pyjama:
        canvas.drawPath(poly([7.5, 3, 16.5, 3, 19, 20, 15, 21, 12, 10.5, 9, 21, 5, 20]), p);
        line(12, 3, 12, 6.5);
        line(5.6, 17.5, 9.6, 18.6);
        line(18.4, 17.5, 14.4, 18.6);
      case GarmentShape.dress:
        canvas.drawPath(poly([9, 3, 12, 5, 15, 3, 16.5, 8, 15, 10, 19.5, 21, 4.5, 21, 9, 10, 7.5, 8]), p);
        line(9, 10, 15, 10);
      case GarmentShape.coat:
        canvas.drawPath(poly([8, 3, 12, 7, 16, 3, 20.5, 6, 19, 21.5, 5, 21.5, 3.5, 6]), p);
        canvas.drawPath(poly([8, 3, 10, 11, 12, 7], close: false), p);
        canvas.drawPath(poly([16, 3, 14, 11, 12, 7], close: false), p);
        line(12, 11.5, 12, 21.5);
      case GarmentShape.saree:
        final body = Path()
          ..moveTo(8.5, 3)
          ..cubicTo(14, 3, 18, 7.5, 17, 13.5)
          ..lineTo(18.5, 21.5)
          ..lineTo(5.5, 21.5)
          ..lineTo(7, 13)
          ..cubicTo(7, 9, 9.5, 6, 8.5, 3)
          ..close();
        canvas.drawPath(body, p);
        line(8.5, 3, 17, 13.5);
        line(9.5, 15, 11, 21.5);
      case GarmentShape.other:
        // A hanger: what every finished garment hangs from.
        final hook = Path()
          ..moveTo(12, 9)
          ..lineTo(12, 7.5)
          ..cubicTo(12, 6.5, 14.2, 6.5, 14.2, 5)
          ..cubicTo(14.2, 3.4, 11, 3, 10.2, 4.6);
        canvas.drawPath(hook, p);
        canvas.drawPath(poly([12, 9, 21, 17, 3, 17]), p);
    }
  }

  @override
  bool shouldRepaint(_GarmentPainter old) => old.shape != shape || old.color != color || old.stroke != stroke;
}
