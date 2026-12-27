import 'package:flutter/material.dart';
import '../theme/ratelio_theme.dart';

/// Compact trendline sparkline for Watchlist rows.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.points,
    required this.color,
    this.width = 58,
    this.height = 24,
  });

  final List<double> points;
  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Container(
            height: 2,
            width: width * 0.7,
            color: context.ratelio.border,
          ),
        ),
      );
    }
    return CustomPaint(
      size: Size(width, height),
      painter: _SparklinePainter(points: points, color: color),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.points, required this.color});

  final List<double> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    var minV = points.first;
    var maxV = points.first;
    for (final p in points) {
      if (p < minV) minV = p;
      if (p > maxV) maxV = p;
    }
    final range = (maxV - minV).abs();
    final effectiveRange = range == 0 ? 1.0 : range;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final normalized = (points[i] - minV) / effectiveRange;
      final y = size.height - 2 - (normalized * (size.height - 4));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.points != points || oldDelegate.color != color;
  }
}
