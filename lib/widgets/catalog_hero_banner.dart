import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// The opening visual moment of the app: a row of catalog-drawer glyphs on
/// a dot-grid textured ink background, with a slow brass light sweep
/// passing across.
class CatalogHeroBanner extends StatefulWidget {
  final String tagline;

  const CatalogHeroBanner({super.key, required this.tagline});

  @override
  State<CatalogHeroBanner> createState() => _CatalogHeroBannerState();
}

class _CatalogHeroBannerState extends State<CatalogHeroBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Container(
        height: 128,
        width: double.infinity,
        color: AppColors.ink,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _DotGridPainter())),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final bandWidth = w * 0.4;
                  return AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final dx = -bandWidth +
                          _controller.value * (w + bandWidth * 2) -
                          bandWidth;
                      return Transform.translate(
                        offset: Offset(dx, -40),
                        child: Transform.rotate(
                          angle: -0.35,
                          child: Container(
                            width: bandWidth,
                            height: constraints.maxHeight + 80,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  AppColors.brass.withOpacity(0.16),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(
                        8,
                        (i) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _DrawerGlyph(highlighted: i % 3 == 0),
                        ),
                      ),
                    ),
                    Text(
                      widget.tagline.toUpperCase(),
                      style: TextStyle(
                        color: AppColors.paper.withOpacity(0.85),
                        fontSize: 11,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerGlyph extends StatelessWidget {
  final bool highlighted;

  const _DrawerGlyph({required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.paper.withOpacity(0.08),
        border: Border.all(color: AppColors.paper.withOpacity(0.25)),
        borderRadius: BorderRadius.circular(2),
      ),
      alignment: Alignment.center,
      child: Container(
        width: 10,
        height: 3,
        decoration: BoxDecoration(
          color: highlighted ? AppColors.brass : AppColors.paper.withOpacity(0.4),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.04);
    const spacing = 14.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}