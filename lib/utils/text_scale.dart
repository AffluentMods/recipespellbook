import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// The most text may grow in all: the device's setting times the app's own.
const double maxTextScale = 2.0;

/// [height] of a block of text at the design size, grown for the text size in
/// use (never shrunk), for the places that need a height before layout.
double scaledHeight(BuildContext context, double height) =>
    height * textGrowth(context);

/// How much larger than designed text is in [context], at least 1.
double textGrowth(BuildContext context) =>
    math.max(1, MediaQuery.textScalerOf(context).scale(12) / 12);

/// The device's text size with the app's own setting on top, never more than
/// [maxTextScale] times the size a text was designed at.
class AppTextScaler extends TextScaler {
  final TextScaler system;
  final double factor;
  const AppTextScaler(this.system, this.factor);

  @override
  double scale(double fontSize) =>
      math.min(system.scale(fontSize) * factor, fontSize * maxTextScale);

  // Still abstract in TextScaler, for code that has not moved on from it.
  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is AppTextScaler && other.system == system && other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);

  @override
  String toString() => 'AppTextScaler($system x $factor)';
}
