import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../constants/flexi_breakpoint.dart';
import 'flexi_config.dart';

/// A root for a Flutter view supplied by a multi-view host.
///
/// Mount one per view under a ViewCollection using runWidget. The host owns
/// the view lifecycle. For a normal runApp tree, use [FlexiConfig] directly.
class FlexiWindow extends StatelessWidget {
  /// The engine view owned by the host.
  final ui.FlutterView view;

  /// Application or widget tree for this view.
  final Widget child;

  /// Layout policy for this window.
  final FlexiBreakpointStrategy breakpointStrategy;

  const FlexiWindow({
    super.key,
    required this.view,
    required this.child,
    this.breakpointStrategy = FlexiBreakpointStrategy.orientationAware,
  });

  @override
  Widget build(BuildContext context) => View(
        view: view,
        child:
            FlexiConfig(breakpointStrategy: breakpointStrategy, child: child),
      );
}

/// Builds a region in reading order. The context has pane-local metrics.
///
/// [bounds] uses logical coordinates relative to the entire window.
typedef FlexiPaneBuilder = Widget Function(
    BuildContext context, int index, int count, Rect bounds);

/// Divides a full window into unobstructed panes for a hinge or half-open fold.
///
/// Place directly below a window-sized [FlexiConfig], before SafeArea or
/// Scaffold. Each pane inherits design settings and has its own MediaQuery.
/// A flat display calls [builder] once. Use SafeArea inside each pane for
/// cutouts. Store shared state above the display when the pane count changes.
class FlexiDisplay extends StatelessWidget {
  /// Builds each pane, starting at the top and then the reading-direction start.
  final FlexiPaneBuilder builder;

  const FlexiDisplay({super.key, required this.builder});

  /// Returns window-relative pane rectangles in reading order.
  static List<Rect> panesOf(MediaQueryData media, TextDirection direction) {
    final window = Offset.zero & media.size;
    if (window.isEmpty) return const [];
    final barriers = media.displayFeatures
        .where((feature) =>
            (feature.type == ui.DisplayFeatureType.hinge ||
                feature.type == ui.DisplayFeatureType.fold) &&
            (!feature.bounds.isEmpty ||
                feature.state == ui.DisplayFeatureState.postureHalfOpened))
        .map((feature) => feature.bounds.intersect(window))
        .where((r) =>
            r.width >= 0 &&
            r.height >= 0 &&
            (r.width == window.width || r.height == window.height));
    final panes = DisplayFeatureSubScreen.subScreensInBounds(window, barriers)
        .where((r) => !r.isEmpty)
        .toList();
    panes.sort((a, b) {
      final row = a.top.compareTo(b.top);
      if (row != 0) return row;
      return direction == TextDirection.rtl
          ? b.right.compareTo(a.right)
          : a.left.compareTo(b.left);
    });
    return panes;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final direction = Directionality.of(context);
    final panes = panesOf(media, direction);
    final parent = FlexiConfig.of(context);
    final config = parent.data.deviceTypeConfig;
    final screen = config.screenInfo;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < panes.length; i++)
          Positioned.fromRect(
            rect: panes[i],
            child: ClipRect(
                child: MediaQuery(
              data: _localMedia(media, panes[i]),
              child: FlexiConfig(
                designMinWidth: config.designMinWidth,
                designMaxWidth: config.designMaxWidth,
                designMinHeight: config.designMinHeight,
                designMaxHeight: config.designMaxHeight,
                targetDevice: config.targetDeviceType,
                mobilePortraitBreakpoint: screen.mobilePortraitBreakpoint,
                mobileLandscapeBreakpoint: screen.mobileLandscapeBreakpoint,
                tabletLandscapeBreakpoint: screen.tabletLandscapeBreakpoint,
                breakpointStrategy: screen.breakpointStrategy,
                allowImplicitRebuilds: parent.allowImplicitRebuilds,
                spacing: parent.spacing,
                typography: parent.typography,
                icons: parent.icons,
                child: Builder(
                    builder: (context) =>
                        builder(context, i, panes.length, panes[i])),
              ),
            )),
          ),
      ],
    );
  }

  static MediaQueryData _localMedia(MediaQueryData media, Rect pane) {
    if (pane.size == media.size) return media;
    final local = media.removeDisplayFeatures(pane);
    final gestures = media.systemGestureInsets;
    return local.copyWith(
      size: pane.size,
      systemGestureInsets: EdgeInsets.fromLTRB(
        (gestures.left - pane.left).clamp(0.0, pane.width),
        (gestures.top - pane.top).clamp(0.0, pane.height),
        (gestures.right - (media.size.width - pane.right))
            .clamp(0.0, pane.width),
        (gestures.bottom - (media.size.height - pane.bottom))
            .clamp(0.0, pane.height),
      ),
      displayFeatures: [
        for (final feature in local.displayFeatures)
          ui.DisplayFeature(
            bounds: feature.bounds.intersect(pane).shift(-pane.topLeft),
            type: feature.type,
            state: feature.state,
          ),
      ],
    );
  }
}
