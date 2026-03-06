import 'package:flutter/material.dart';
import 'dart:math' as math;

class AppBackground extends StatelessWidget {
  final Widget child;
  final bool usePattern;

  const AppBackground({super.key, required this.child, this.usePattern = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.pink.withOpacity(0.1),
            Colors.purple.withOpacity(0.05),
            Colors.blue.withOpacity(0.02),
          ],
        ),
      ),
      child: Stack(children: [if (usePattern) _buildPattern(), child]),
    );
  }

  Widget _buildPattern() {
    return CustomPaint(
      painter: BackgroundPatternPainter(),
      size: Size.infinite,
    );
  }
}

class BackgroundPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Vẽ các hình tròn trang trí
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    // Vẽ các hoa nhỏ trang trí
    final flowerPaint = Paint()
      ..color = Colors.pink.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    // Vẽ các hình tròn trang trí
    _drawCircles(canvas, size, circlePaint);

    // Vẽ các hoa nhỏ trang trí
    _drawFlowers(canvas, size, flowerPaint);
  }

  void _drawCircles(Canvas canvas, Size size, Paint paint) {
    final circles = [
      Offset(size.width * 0.1, size.height * 0.2),
      Offset(size.width * 0.8, size.height * 0.1),
      Offset(size.width * 0.7, size.height * 0.6),
      Offset(size.width * 0.2, size.height * 0.8),
      Offset(size.width * 0.9, size.height * 0.7),
    ];

    for (final center in circles) {
      canvas.drawCircle(center, 20, paint);
      canvas.drawCircle(center, 15, paint);
    }
  }

  void _drawFlowers(Canvas canvas, Size size, Paint paint) {
    final flowers = [
      {'center': Offset(size.width * 0.15, size.height * 0.4), 'size': 12.0},
      {'center': Offset(size.width * 0.6, size.height * 0.3), 'size': 15.0},
      {'center': Offset(size.width * 0.85, size.height * 0.85), 'size': 10.0},
      {'center': Offset(size.width * 0.3, size.height * 0.9), 'size': 8.0},
    ];

    for (final flower in flowers) {
      final center = flower['center'] as Offset;
      final radius = flower['size'] as double;

      _drawFlower(canvas, center, radius, paint);
    }
  }

  void _drawFlower(Canvas canvas, Offset center, double size, Paint paint) {
    final petalCount = 6;
    final angleStep = 2 * math.pi / petalCount;

    for (int i = 0; i < petalCount; i++) {
      final angle = i * angleStep;
      final petalX = center.dx + size * 0.8 * math.cos(angle);
      final petalY = center.dy + size * 0.8 * math.sin(angle);

      final petalCenter = Offset(petalX, petalY);
      canvas.drawCircle(petalCenter, size * 0.4, paint);
    }

    canvas.drawCircle(center, size * 0.3, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
