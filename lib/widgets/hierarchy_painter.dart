import 'package:flutter/material.dart';

/// A custom painter for drawing clear hierarchical lines between parent and child nodes.
class HierarchyPainter extends CustomPainter {
  final int childCount;
  final Color color;

  HierarchyPainter({required this.childCount, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (childCount == 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Define the vertical positions for the lines.
    const parentAttachmentY = 0.0;
    const horizontalLineY = 15.0;
    const childAttachmentY = 30.0;

    final centerX = size.width / 2;

    // 1. Draw the main vertical line descending from the parent.
    canvas.drawLine(
      Offset(centerX, parentAttachmentY),
      Offset(centerX, horizontalLineY),
      paint,
    );

    // 2. If there's only one child, draw a direct line to it.
    if (childCount == 1) {
      canvas.drawLine(
        Offset(centerX, horizontalLineY),
        Offset(centerX, childAttachmentY),
        paint,
      );
    }
    // 3. If there are multiple children, draw a horizontal bar and vertical drops.
    else {
      final childNodeWidth = size.width / childCount;
      final startX = childNodeWidth / 2;
      final endX = size.width - (childNodeWidth / 2);

      // Draw the horizontal bar connecting all children.
      canvas.drawLine(
        Offset(startX, horizontalLineY),
        Offset(endX, horizontalLineY),
        paint,
      );

      // Draw a small vertical drop line for each child.
      for (int i = 0; i < childCount; i++) {
        final childX = startX + (childNodeWidth * i);
        canvas.drawLine(
          Offset(childX, horizontalLineY),
          Offset(childX, childAttachmentY),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant HierarchyPainter oldDelegate) =>
      oldDelegate.childCount != childCount || oldDelegate.color != color;
}
