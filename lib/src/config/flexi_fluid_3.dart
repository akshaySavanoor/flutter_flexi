import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../../flexi_ui.dart';

/// A class that handles multi-stage fluid scaling across three breakpoints.
///
/// It interpolates values smoothly between [mobile] -> [tablet] and [tablet] -> [desktop]
/// based on the current screen width.
@immutable
class FlexiFluid3 {
  /// The value to use at the mobile breakpoint.
  final double mobile;

  /// The value to use at the tablet breakpoint.
  final double tablet;

  /// The value to use at the desktop breakpoint.
  final double desktop;

  const FlexiFluid3({
    required this.mobile,
    required this.tablet,
    required this.desktop,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FlexiFluid3 &&
          other.runtimeType == runtimeType &&
          other.mobile == mobile &&
          other.tablet == tablet &&
          other.desktop == desktop);

  @override
  int get hashCode => Object.hash(mobile, tablet, desktop);

  /// Resolves the fluid value based on the current context.
  ///
  /// Uses [Flexi.of(context)] to get scaling parameters.
  double resolve(BuildContext context) {
    final flexiData = Flexi.of(context, aspect: FlexiAspect.width);

    final width = flexiData.screenWidth;
    final config = flexiData.deviceTypeConfig;

    // We define our interpolation points:
    // P1: designMinWidth (Mobile Start) -> value: mobile
    // P2: mobileLandscapeBreakpoint (Tablet Start) -> value: tablet
    // P3: designMaxWidth (Desktop End) -> value: desktop

    final p1 = config.designMinWidth;
    final p2 = config.screenInfo.mobileLandscapeBreakpoint;
    final p3 = config.designMaxWidth;

    if (width <= p1) return mobile;
    if (width >= p3) return desktop;

    // A custom design range may exclude the tablet anchor.
    if (p2 <= p1 || p2 >= p3) {
      return lerpDouble(mobile, desktop, (width - p1) / (p3 - p1))!;
    }
    if (width < p2) {
      return lerpDouble(mobile, tablet, (width - p1) / (p2 - p1))!;
    }
    return lerpDouble(tablet, desktop, (width - p2) / (p3 - p2))!;
  }
}
