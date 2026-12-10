import 'dart:math' as math;

import 'package:flutter/material.dart';

/// T16: grey full circle with a teal arc from the top; [sweep] goes 0..1.
class RingPainter extends CustomPainter {
  RingPainter(this.sweep);
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(6), 0, 2 * math.pi, false, stroke..color = Colors.grey.shade300);
    canvas.drawArc(rect.deflate(6), -math.pi / 2, sweep * 2 * math.pi, false, stroke..color = Colors.teal);
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) => oldDelegate.sweep != sweep;
}
