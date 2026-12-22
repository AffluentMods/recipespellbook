import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// The most text may grow in all: the device's setting times the app's own.
const double maxTextScale = 2.0;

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
