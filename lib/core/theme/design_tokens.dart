import 'package:flutter/material.dart';

/// Spacing, radius and motion constants shared across the whole app, so
/// "premium and consistent" is a property of the tokens rather than
/// something every screen has to remember to match by eye.
class Spacing {
  Spacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
}

class Radii {
  Radii._();
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

/// Durations and curves for the app's motion language: calm and physical
/// rather than snappy-for-its-own-sake. [spring] is used for anything the
/// user directly touches (selection, press feedback); [standard] is used
/// for state changes the user didn't just physically cause (data arriving,
/// a screen appearing).
class Motion {
  Motion._();
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 450);
  static const Duration ambient = Duration(milliseconds: 1600);

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
  static const Curve enter = Curves.easeOutQuart;
}
