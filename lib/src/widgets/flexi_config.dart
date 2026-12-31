import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../config/device_type_config.dart';
import '../config/flexi_design_config.dart';
import '../config/screen_adaptive_data.dart';
import '../constants/constants.dart';
import '../constants/flexi_aspect.dart';
import '../constants/flexi_breakpoint.dart';
import 'flexi_debug_overlay.dart';

/// A widget that provides [ScreenAdaptiveData] to its descendants using an [InheritedModel].
///
/// This widget should be placed at the root of your application (usually wrapping [MaterialApp])
/// to enable responsive scaling across the entire project. It captures [MediaQuery] changes
/// and provides granular rebuilds via the 'width', 'height', 'pixelRatio', and 'breakpoint' aspects.
class FlexiConfig extends StatelessWidget {
  static FlexiInheritedWidget of(BuildContext context) {
    final widget =
        context.dependOnInheritedWidgetOfExactType<FlexiInheritedWidget>();
    if (widget == null) {
      throw FlutterError(
          'FlexiConfig not found in context. Make sure to wrap your app with FlexiConfig.');
    }
    return widget;
  }

  /// The widget below this widget in the tree.
  final Widget child;

  /// The minimum width used during the design phase (default: 360).
  final double designMinWidth;

  /// The maximum width used during the design phase (default: 1440).
  final double designMaxWidth;

  /// The minimum height used during the design phase (default: 480).
  final double designMinHeight;

  /// The maximum height used during the design phase (default: 1024).
  final double designMaxHeight;

  /// The breakpoint below which a device in portrait mode is considered a phone (default: 600).
  final double mobilePortraitBreakpoint;

  /// The breakpoint below which a device in landscape mode is considered a phone (default: 768).
  final double mobileLandscapeBreakpoint;

  /// The breakpoint above which a device in landscape mode is considered a desktop (default: 1100).
  final double tabletLandscapeBreakpoint;

  /// The primary device type this application was designed for.
  final TargetDeviceType targetDevice;

  /// If `true`, this widget will wrap its child in a [LayoutBuilder] to derive
  /// dimensions from parent constraints instead of [MediaQuery].
  ///
  /// This is useful when [FlexiConfig] is used inside nested responsive layouts
  /// (e.g., inside a dialog, bottom sheet, or split-pane).
  ///
  /// Defaults to `false` (uses [MediaQuery]).
  final bool useParentConstraints;

  /// Explicit insets in local coordinates for a panel overlapping a cutout.
  /// By default only axes spanning the window inherit its padding.
  final EdgeInsets? safePadding;

  /// If `true`, displays a debug overlay with screen metrics.
  ///
  /// This overlay is visible in debug and profile modes.
  /// Defaults to `false`.
  final bool showDebugOverlay;

  /// If `true`, allows widgets to rebuild without specifying an aspect.
  ///
  /// **Performance Warning**: Setting this to `true` may cause unnecessary rebuilds
  /// when *any* aspect of the responsive data changes. It is strictly recommended
  /// to set this to `false` and always specify aspects (e.g., `Flexi.of(context, aspect: FlexiAspect.width)`).
  ///
  /// Defaults to `false`.
  final bool allowImplicitRebuilds;

  /// Custom spacing configuration.
  final FlexiSpacingConfig spacing;

  /// Custom typography configuration.
  final FlexiTypographyConfig typography;

  /// Custom icon size configuration.
  final FlexiIconConfig icons;

  const FlexiConfig({
    super.key,
    required this.child,
    this.designMinWidth = 360,
    this.designMaxWidth = 1440,
    this.designMinHeight = 480,
    this.designMaxHeight = 1024,
    this.mobilePortraitBreakpoint = 600,
    this.mobileLandscapeBreakpoint = 768,
    this.tabletLandscapeBreakpoint = 1100,
    this.targetDevice = TargetDeviceType.mobilePortrait,
    this.useParentConstraints = false,
    this.safePadding,
    this.showDebugOverlay = false,
    this.allowImplicitRebuilds = false,
    this.spacing = FlexiSpacingConfig.defaultConfig,
    this.typography = FlexiTypographyConfig.defaultConfig,
    this.icons = FlexiIconConfig.defaultConfig,
  });

  @override
  Widget build(BuildContext context) {
    if (useParentConstraints) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return _buildWithDimensions(
            context,
            width: constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width,
            height: constraints.hasBoundedHeight
                ? constraints.maxHeight
                : MediaQuery.sizeOf(context).height,
          );
        },
      );
    }
    final size = MediaQuery.sizeOf(context);
    return _buildWithDimensions(context,
        width: size.width, height: size.height);
  }

  Widget _buildWithDimensions(
    BuildContext context, {
    required double width,
    required double height,
  }) {
    assert(designMinHeight > 0 && designMaxHeight >= designMinHeight);
    assert(designMinWidth > 0, 'designMinWidth must be greater than zero');
    assert(designMaxWidth >= designMinWidth,
        'designMaxWidth must be >= designMinWidth');
    assert(
        mobilePortraitBreakpoint > 0, 'mobilePortraitBreakpoint must be > 0');
    assert(mobilePortraitBreakpoint < mobileLandscapeBreakpoint,
        'mobilePortraitBreakpoint must be < mobileLandscapeBreakpoint');
    assert(mobileLandscapeBreakpoint < tabletLandscapeBreakpoint,
        'mobileLandscapeBreakpoint must be < tabletLandscapeBreakpoint');

    final padding = safePadding ?? MediaQuery.paddingOf(context);
    final window = useParentConstraints && safePadding == null
        ? MediaQuery.sizeOf(context)
        : null;
    // Derive orientation from current dimensions for better support in nested layouts
    final orientation =
        width > height ? Orientation.landscape : Orientation.portrait;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);

    FlexiBreakpoint breakpoint;
    if (orientation == Orientation.portrait) {
      breakpoint = width < mobilePortraitBreakpoint
          ? FlexiBreakpoint.mobilePortrait
          : FlexiBreakpoint.tablet;
    } else {
      if (width < mobileLandscapeBreakpoint) {
        breakpoint = FlexiBreakpoint.mobileLandscape;
      } else if (width < tabletLandscapeBreakpoint) {
        breakpoint = FlexiBreakpoint.tablet; // Generic tablet
      } else {
        breakpoint = FlexiBreakpoint.desktop;
      }
    }

    final screenInfo = ScreenInfo(
      width: width,
      height: height,
      mobilePortraitBreakpoint: mobilePortraitBreakpoint,
      mobileLandscapeBreakpoint: mobileLandscapeBreakpoint,
      tabletLandscapeBreakpoint: tabletLandscapeBreakpoint,
      orientation: orientation,
    );

    final deviceTypeConfig = DeviceTypeConfig(
      screenInfo: screenInfo,
      designMinWidth: designMinWidth,
      designMaxWidth: designMaxWidth,
      designMinHeight: designMinHeight,
      designMaxHeight: designMaxHeight,
      targetDeviceType: targetDevice,
    );

    final blockSizeHorizontal = width / 100;
    final blockSizeVertical = height / 100;
    final safeAreaHorizontal =
        window == null || width == window.width ? padding.horizontal : 0.0;
    final safeAreaVertical =
        window == null || height == window.height ? padding.vertical : 0.0;
    final safeBlockHorizontal =
        (width - safeAreaHorizontal).clamp(0.0, width) / 100;
    final safeBlockVertical =
        (height - safeAreaVertical).clamp(0.0, height) / 100;

    final data = ScreenAdaptiveData(
      screenWidth: width,
      screenHeight: height,
      orientation: orientation,
      devicePixelRatio: devicePixelRatio,
      blockSizeHorizontal: blockSizeHorizontal,
      blockSizeVertical: blockSizeVertical,
      safeBlockHorizontal: safeBlockHorizontal,
      safeBlockVertical: safeBlockVertical,
      deviceTypeConfig: deviceTypeConfig,
      breakpoint: breakpoint,
    );

    var content = child;
    if (showDebugOverlay && (kDebugMode || kProfileMode)) {
      content = FlexiDebugOverlay(child: child);
    }

    return FlexiInheritedWidget(
      data: data,
      spacing: spacing,
      typography: typography,
      icons: icons,
      allowImplicitRebuilds: allowImplicitRebuilds,
      child: content,
    );
  }
}

/// InheritedWidget that propagates [ScreenAdaptiveData] and design configuration down the tree.
class FlexiInheritedWidget extends InheritedModel<FlexiAspect> {
  final ScreenAdaptiveData data;
  final FlexiSpacingConfig spacing;
  final FlexiTypographyConfig typography;
  final FlexiIconConfig icons;
  final bool allowImplicitRebuilds;

  const FlexiInheritedWidget({
    super.key,
    required this.data,
    required this.spacing,
    required this.typography,
    required this.icons,
    required this.allowImplicitRebuilds,
    required super.child,
  });

  /// Accesses [ScreenAdaptiveData] given an aspect.
  static ScreenAdaptiveData? of(BuildContext context, {FlexiAspect? aspect}) {
    // If no aspect is provided, we use FlexiAspect.implicit to allow
    // updateShouldNotifyDependent to manage rebuilds based on strict mode.
    return InheritedModel.inheritFrom<FlexiInheritedWidget>(context,
            aspect: aspect ?? FlexiAspect.implicit)
        ?.data;
  }

  @override
  bool updateShouldNotify(FlexiInheritedWidget oldWidget) {
    return allowImplicitRebuilds != oldWidget.allowImplicitRebuilds ||
        data != oldWidget.data ||
        spacing != oldWidget.spacing ||
        typography != oldWidget.typography ||
        icons != oldWidget.icons;
  }

  @override
  bool updateShouldNotifyDependent(
    FlexiInheritedWidget oldWidget,
    Set<FlexiAspect> dependencies,
  ) {
    final config = data.deviceTypeConfig;
    final previous = oldWidget.data.deviceTypeConfig;
    final targetChanged = config.targetDeviceType != previous.targetDeviceType;
    if (dependencies.contains(FlexiAspect.width) &&
        (data.screenWidth != oldWidget.data.screenWidth ||
            data.safeBlockHorizontal != oldWidget.data.safeBlockHorizontal ||
            config.designMinWidth != previous.designMinWidth ||
            config.designMaxWidth != previous.designMaxWidth ||
            config.screenInfo.mobileLandscapeBreakpoint !=
                previous.screenInfo.mobileLandscapeBreakpoint ||
            targetChanged ||
            spacing != oldWidget.spacing ||
            typography != oldWidget.typography ||
            icons != oldWidget.icons)) {
      return true;
    }
    if (dependencies.contains(FlexiAspect.height) &&
        (data.screenHeight != oldWidget.data.screenHeight ||
            data.safeBlockVertical != oldWidget.data.safeBlockVertical ||
            config.designMinHeight != previous.designMinHeight ||
            config.designMaxHeight != previous.designMaxHeight ||
            targetChanged)) {
      return true;
    }
    if (dependencies.contains(FlexiAspect.pixelRatio) &&
        data.devicePixelRatio != oldWidget.data.devicePixelRatio) {
      return true;
    }
    if (dependencies.contains(FlexiAspect.breakpoint) &&
        (data.breakpoint != oldWidget.data.breakpoint ||
            data.orientation != oldWidget.data.orientation ||
            targetChanged)) {
      return true;
    }

    return allowImplicitRebuilds && dependencies.contains(FlexiAspect.implicit);
  }
}

/// Convenience class for accessing [ScreenAdaptiveData] from the widget tree.
class Flexi {
  /// Accesses the [ScreenAdaptiveData] provided by the nearest [FlexiConfig].
  ///
  /// Using this method with an [aspect] ensures that your widget only rebuilds
  /// when the specific dimension or property changes.
  static ScreenAdaptiveData of(BuildContext context, {FlexiAspect? aspect}) {
    final data = FlexiInheritedWidget.of(context, aspect: aspect);
    if (data == null) {
      throw FlutterError('FlexiConfig not found in context.');
    }
    return data;
  }
}
