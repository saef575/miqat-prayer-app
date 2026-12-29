import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints a subtle, refined Islamic 8-point star geometric pattern for headers.
class IslamicPatternPainter extends CustomPainter {
  const IslamicPatternPainter({
    required this.color,
    this.spacing = 54,
  });

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final cols = (size.width / spacing).ceil() + 1;
    final rows = (size.height / spacing).ceil() + 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * spacing;
        final cy = r * spacing;
        _drawEightPointStar(canvas, Offset(cx, cy), spacing * 0.34, paint);
      }
    }
  }

  void _drawEightPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final path1 = Path();
    final path2 = Path();

    for (var i = 0; i < 4; i++) {
      final a1 = (i * 90) * math.pi / 180.0;
      final a2 = (i * 90 + 45) * math.pi / 180.0;

      final p1 = Offset(
        center.dx + radius * math.cos(a1),
        center.dy + radius * math.sin(a1),
      );
      final p2 = Offset(
        center.dx + radius * math.cos(a2),
        center.dy + radius * math.sin(a2),
      );

      if (i == 0) {
        path1.moveTo(p1.dx, p1.dy);
        path2.moveTo(p2.dx, p2.dy);
      } else {
        path1.lineTo(p1.dx, p1.dy);
        path2.lineTo(p2.dx, p2.dy);
      }
    }
    path1.close();
    path2.close();

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing;
}

/// Paints the graduated compass dial with Arabic cardinal labels.
class CompassDialPainter extends CustomPainter {
  const CompassDialPainter({
    required this.ringColor,
    required this.tickColor,
    required this.accentColor,
    required this.textColor,
  });

  final Color ringColor;
  final Color tickColor;
  final Color accentColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer and inner decorative rings
    final outerPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius - 4, outerPaint);

    final innerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius - 26, innerPaint);

    // Degree tick marks (every 5 degrees)
    for (var deg = 0; deg < 360; deg += 5) {
      final isMajor = deg % 30 == 0;
      final isCardinal = deg % 90 == 0;
      final angle = (deg - 90) * math.pi / 180.0;

      final outerR = radius - 6;
      final innerR = isCardinal
          ? radius - 22
          : isMajor
              ? radius - 16
              : radius - 11;

      final tickPaint = Paint()
        ..color = isCardinal
            ? (deg == 0 ? accentColor : textColor)
            : tickColor.withValues(alpha: isMajor ? 0.85 : 0.4)
        ..strokeWidth = isCardinal ? 2.6 : (isMajor ? 1.5 : 1.0)
        ..strokeCap = StrokeCap.round;

      final p1 = Offset(
        center.dx + innerR * math.cos(angle),
        center.dy + innerR * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + outerR * math.cos(angle),
        center.dy + outerR * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Arabic cardinal directions: ش (N), ق (E), ج (S), غ (W)
    final cardinals = [
      (0, 'ش', accentColor),
      (90, 'ق', textColor),
      (180, 'ج', textColor),
      (270, 'غ', textColor),
    ];

    for (final (deg, label, color) in cardinals) {
      final angle = (deg - 90) * math.pi / 180.0;
      final labelR = radius - 40;
      final pos = Offset(
        center.dx + labelR * math.cos(angle),
        center.dy + labelR * math.sin(angle),
      );

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: deg == 0 ? 18 : 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

      tp.paint(
        canvas,
        Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.textColor != textColor;
}
