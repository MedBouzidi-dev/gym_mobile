import 'dart:math' as math;

import 'package:flutter/material.dart';

class MeasurementChart extends StatelessWidget {
  const MeasurementChart({
    super.key,
    required this.title,
    required this.values,
    required this.unit,
    required this.color,
  });

  final String title;
  final List<double> values;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
    color: Colors.grey[900],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 165,
            width: double.infinity,
            child: CustomPaint(
              painter: _LinePainter(values: values, color: color, unit: unit),
            ),
          ),
        ],
      ),
    ),
  );
}

class _LinePainter extends CustomPainter {
  const _LinePainter({
    required this.values,
    required this.color,
    required this.unit,
  });
  final List<double> values;
  final Color color;
  final String unit;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    const left = 43.0;
    const right = 9.0;
    const top = 14.0;
    const bottom = 23.0;
    final chart = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final spread = math.max(maximum - minimum, 1.0).toDouble();
    final lower = minimum - spread * 0.12;
    final upper = maximum + spread * 0.12;

    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final y = chart.top + chart.height * index / 3;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
    }

    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = chart.left + chart.width * index / (values.length - 1);
      final normalized = (values[index] - lower) / (upper - lower);
      final y = chart.bottom - chart.height * normalized;
      points.add(Offset(x, y));
    }

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    for (var index = 0; index < points.length; index++) {
      canvas.drawCircle(points[index], 4, Paint()..color = color);
      canvas.drawCircle(points[index], 2, Paint()..color = Colors.black);
      _drawLabel(
        canvas,
        '${values[index].toStringAsFixed(1)}$unit',
        Offset(points[index].dx, points[index].dy - 17),
        color,
      );
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset center, Color textColor) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        center.dx - painter.width / 2,
        math.max(0, center.dy - painter.height / 2),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.color != color ||
      oldDelegate.unit != unit;
}
