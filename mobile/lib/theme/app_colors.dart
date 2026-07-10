import 'package:flutter/material.dart';

/// Design tokens lifted directly from the Vytaria.dc.html prototype.
class AppColors {
  AppColors._();

  static const background = Color(0xFFFBF7F0);
  static const outerBackground = Color(0xFFEFE9DE);
  static const ink = Color(0xFF1F2A24);
  static const accent = Color(0xFFFF6B4A);
  static const danger = Color(0xFFD93C3C);

  /// Notification-only tones — kept distinct from [accent]/category colors
  /// so a toast's meaning (success/warning/info) never gets confused with a
  /// call-to-action or a category chip.
  static const success = Color(0xFF1FA463);
  static const warning = Color(0xFFCC9500);
  static const info = Color(0xFF3B82C4);

  static Color inkAlpha(double opacity) => ink.withValues(alpha: opacity);

  static const inkBorderSoft = Color(0x1F1F2A24); // rgba(31,42,36,0.12)
  static const inkBorderFaint = Color(0x141F2A24); // rgba(31,42,36,0.08)
  static const inkBorderFainter = Color(0x1A1F2A24); // rgba(31,42,36,0.1)
}
