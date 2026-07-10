import 'package:flutter/material.dart';

/// Design tokens lifted directly from the Sortir.dc.html prototype.
class AppColors {
  AppColors._();

  static const background = Color(0xFFFBF7F0);
  static const outerBackground = Color(0xFFEFE9DE);
  static const ink = Color(0xFF1F2A24);
  static const accent = Color(0xFFFF6B4A);
  static const danger = Color(0xFFD93C3C);

  static Color inkAlpha(double opacity) => ink.withOpacity(opacity);

  static const inkBorderSoft = Color(0x1F1F2A24); // rgba(31,42,36,0.12)
  static const inkBorderFaint = Color(0x141F2A24); // rgba(31,42,36,0.08)
  static const inkBorderFainter = Color(0x1A1F2A24); // rgba(31,42,36,0.1)
}
