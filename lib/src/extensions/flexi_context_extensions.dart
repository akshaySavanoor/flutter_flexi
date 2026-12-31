import 'package:flutter/widgets.dart';

import '../config/screen_adaptive_config_provider.dart';
import '../config/responsive_card_config_provider.dart';
import 'flexi_safe_scaling.dart';
import '../constants/constants.dart';
import '../constants/flexi_aspect.dart';
import '../constants/flexi_breakpoint.dart';
import '../widgets/flexi_config.dart';

/// Semantic extensions for [BuildContext] to simplify access to Flexi UI data.
extension FlexiContext on BuildContext {
  /// Each getter subscribes to its relevant [FlexiAspect] during build.
  /// Read values where needed and avoid storing the context-backed helper.
  FlexiHelper get flexi => FlexiHelper(this);
}

/// Helper class to provide semantic access to [FlexiConfig] data.
class FlexiHelper {
  final BuildContext _context;

  FlexiHelper(this._context);

  /// The current layout tier.
  FlexiBreakpoint get breakpoint =>
      Flexi.watch(_context, aspect: FlexiAspect.breakpoint).breakpoint;

  /// The configured design target, independent of the current layout tier.
  TargetDeviceType get deviceType =>
      Flexi.watch(_context, aspect: FlexiAspect.breakpoint)
          .deviceTypeConfig
          .targetDeviceType;

  /// The current window or panel size in logical pixels.
  Size get screenSize => Size(screenWidth, screenHeight);

  /// The current width in logical pixels.
  double get screenWidth => Flexi.widthOf(_context);

  /// The current height in logical pixels.
  double get screenHeight => Flexi.heightOf(_context);

  /// The current device pixel ratio.
  double get devicePixelRatio =>
      Flexi.watch(_context, aspect: FlexiAspect.pixelRatio).devicePixelRatio;

  /// Orientation of the measured window or panel.
  Orientation get orientation =>
      Flexi.watch(_context, aspect: FlexiAspect.breakpoint).orientation;

  /// A fraction of the available width, e.g. w(0.5) for half.
  double w(num fraction) => fraction.w(_context);

  /// A fraction of the available height.
  double h(num fraction) => fraction.h(_context);

  /// Scale a width from the configured design target.
  double rw(num value) => value.rw(_context);

  /// Scale a height from the configured design target.
  double rh(num value) => value.rh(_context);

  /// Interpolate across the design width range.
  double aw(num min, num max) => min.aw(max, _context);

  /// Interpolate across the design height range.
  double ah(num min, num max) => min.ah(max, _context);

  /// Scale to the nearest responsive card or fall back to design width.
  double fw(num value) => value.fw(_context);

  /// Scale to the nearest responsive card or fall back to design height.
  double fh(num value) => value.fh(_context);

  /// Scale uniformly inside a responsive card.
  double fs(num value) => value.fs(_context);

  /// Whether either mobile layout is active.
  bool get isMobile {
    final current = breakpoint;
    return current == FlexiBreakpoint.mobilePortrait ||
        current == FlexiBreakpoint.mobileLandscape;
  }

  /// Whether the current device is categorized as a tablet.
  bool get isTablet => breakpoint == FlexiBreakpoint.tablet;

  /// Whether the current device is categorized as a desktop.
  bool get isDesktop => breakpoint == FlexiBreakpoint.desktop;

  /// Whether the screen is in portrait orientation.
  bool get isPortrait => orientation == Orientation.portrait;

  /// Whether the screen is in landscape orientation.
  bool get isLandscape => orientation == Orientation.landscape;
}
