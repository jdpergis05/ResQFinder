import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class ConePainter extends CustomPainter {
  final Color color;
  final double length;
  final double width;

  const ConePainter({
    this.color = const Color(0xFF2196F3),
    this.length = 150.0,
    this.width = 80.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final path = ui.Path()
      ..moveTo(cx, cy)
      ..lineTo(cx - width / 2, cy - length)
      ..lineTo(cx + width / 2, cy - length)
      ..close();

    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(cx, cy),
        Offset(cx, cy - length),
        [color.withOpacity(0.35), color.withOpacity(0.0)],
      )
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ConePainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.length != length ||
      oldDelegate.width != width;
}
