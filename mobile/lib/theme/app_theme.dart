import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Text style helper matching the prototype's `font-family:Manrope,sans-serif`
/// headings vs system-ui body text.
class AppText {
  AppText._();

  static TextStyle manrope({
    required double size,
    required FontWeight weight,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.manrope(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double size = 14.5,
    Color color = AppColors.ink,
    double? height,
    FontWeight weight = FontWeight.w400,
  }) {
    return TextStyle(fontSize: size, color: color, height: height, fontWeight: weight);
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.accent,
      primary: AppColors.accent,
      surface: AppColors.background,
    ),
    textTheme: TextTheme(bodyMedium: AppText.body()),
  );
}
