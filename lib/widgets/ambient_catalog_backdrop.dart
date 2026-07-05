import 'dart:math';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A quiet library backdrop: rows of book spines along the top and bottom
/// edges (like distant shelves), plus a soft warm glow near the top, as if
/// the catalog is lit by a single reading lamp. Everything is drawn at
/// low opacity with a single CustomPainter — cheap to render, doesn't
/// compete with the cards sitting on top of it.
class AmbientCatalogBackdrop extends StatelessWidget {
  const AmbientCatalogBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _LibraryBackdropPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _LibraryBackdropPainter extends CustomPainter {
  // Muted jewel tones for the book spines — same family as the alphabet
  // tab palette, so it feels like one coherent design rather than two.
  static const List<Color> _spineColors = [
    AppColors.brass,
    Color(0xFF7FA6A0),
    Color(0xFF9B7EDE),
    Color(0xFFDE8F6E),
    AppColors.brassDark,
    Color(0xFF6E8B74),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _paintLampGlow(canvas, size);
    _paintShelf(canvas, size, top: 0, height: size.height * 0.16, seed: 11, opacity: 0.10);
    _paintShelf(canvas, size, top: size.height - size.height * 0.18, height: size.height * 0.18, seed: 47, opacity: 0.08);
  }

  void _paintLampGlow(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, 0);
    final radius = size.width * 0.9;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.brass.withOpacity(0.10),
          AppColors.brass.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  /// Draws a single row of book "spines" — vertical bars of varying
  /// width/height/color — like looking at a shelf from a slight distance.
  void _paintShelf(
    Canvas canvas,
    Size size, {
    required double top,
    required double height,
    required int seed,
    required double opacity,
  }) {
    final random = Random(seed);
    double x = -20;

    while (x < size.width + 20) {
      final spineWidth = 10.0 + random.nextDouble() * 16.0;
      final spineHeight = height * (0.55 + random.nextDouble() * 0.45);
      final color = _spineColors[random.nextInt(_spineColors.length)];

      final rect = Rect.fromLTWH(
        x,
        top + (height - spineHeight),
        spineWidth,
        spineHeight,
      );

      final paint = Paint()..color = color.withOpacity(opacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );

      // Thin "gilt line" near the top of each spine — a small book-cover
      // detail that reads nicely even at this low an opacity.
      final linePaint = Paint()
        ..color = AppColors.brass.withOpacity(opacity * 0.9)
        ..strokeWidth = 1;
      canvas.drawLine(
        Offset(rect.left + 2, rect.top + 6),
        Offset(rect.right - 2, rect.top + 6),
        linePaint,
      );

      x += spineWidth + 3 + random.nextDouble() * 4;
    }
  }

  @override
  bool shouldRepaint(covariant _LibraryBackdropPainter oldDelegate) => false;
}