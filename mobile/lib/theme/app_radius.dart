import 'package:flutter/material.dart';

/// Corner-radius design tokens shared across the app, lifted from the
/// prototype's repeated `border-radius` values so every widget stays in
/// sync instead of re-declaring the same magic numbers.
class AppRadius {
  AppRadius._();

  static const double tiny = 2;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 18;
  static const double card = 20;
  static const double pill = 100;

  static BorderRadius get tinyAll => BorderRadius.circular(tiny);
  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get cardAll => BorderRadius.circular(card);
  static BorderRadius get pillAll => BorderRadius.circular(pill);
}
