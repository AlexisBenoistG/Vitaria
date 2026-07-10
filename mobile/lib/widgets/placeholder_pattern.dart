import 'package:flutter/material.dart';

/// Reproduces the prototype's `repeating-linear-gradient(45deg, ...)` photo
/// placeholder — diagonal stripes tinted with the activity's category color.
class PlaceholderPattern extends StatelessWidget {
  final Color categoryColor;
  final double lightMix;
  final double darkMix;
  final double stripeWidth;
  final Widget? child;

  const PlaceholderPattern({
    super.key,
    required this.categoryColor,
    this.lightMix = 0.18,
    this.darkMix = 0.09,
    this.stripeWidth = 12,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(Colors.white, categoryColor, lightMix)!;
    final dark = Color.lerp(Colors.white, categoryColor, darkMix)!;
    return CustomPaint(
      painter: _DiagonalStripePainter(light: light, dark: dark, stripeWidth: stripeWidth),
      child: SizedBox.expand(child: child),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  final Color light;
  final Color dark;
  final double stripeWidth;

  _DiagonalStripePainter({required this.light, required this.dark, required this.stripeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint()..color = light);

    final paint = Paint()..color = dark;
    final diagonal = size.width + size.height;
    final period = stripeWidth * 2;
    canvas.save();
    canvas.rotate(0.7854); // 45deg
    for (double x = -diagonal; x < diagonal * 2; x += period) {
      canvas.drawRect(Rect.fromLTWH(x, -diagonal, stripeWidth, diagonal * 3), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiagonalStripePainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.dark != dark || oldDelegate.stripeWidth != stripeWidth;
}
