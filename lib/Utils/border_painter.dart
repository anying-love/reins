import 'package:flutter/material.dart';

class BorderPainter extends CustomPainter {
  final Color? color;
  final double strokeWidth;
  final Radius borderRadius;
  final EdgeInsets padding;

  BorderPainter({
    this.color,
    this.borderRadius = const Radius.circular(0.0),
    this.padding = EdgeInsets.zero,
    this.strokeWidth = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color ?? const Color(0xFF000000);

    final borderRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2 + padding.left,
        strokeWidth / 2 + padding.top,
        size.width - strokeWidth - padding.horizontal,
        size.height - strokeWidth - padding.vertical,
      ),
      borderRadius,
    );

    canvas.drawRRect(borderRect, paint);
  }

  @override
  bool shouldRepaint(BorderPainter oldDelegate) =>
      color != oldDelegate.color ||
      borderRadius != oldDelegate.borderRadius ||
      padding != oldDelegate.padding ||
      strokeWidth != oldDelegate.strokeWidth;
}
