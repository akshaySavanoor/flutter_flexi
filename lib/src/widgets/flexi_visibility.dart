import 'package:flutter/widgets.dart';
import '../widgets/flexi_config.dart';
import '../constants/flexi_aspect.dart';
import '../constants/flexi_breakpoint.dart';

/// A widget that efficiently hides/shows its child based on breakpoints.
///
/// By default a hidden child is removed. Enable [maintainState] to retain it.
class FlexiVisibility extends StatelessWidget {
  /// The widget to show.
  final Widget child;

  /// Whether to show the child on mobile breakpoints.
  final bool mobile;

  /// Whether to show the child on tablet breakpoints.
  final bool tablet;

  /// Whether to show the child on desktop breakpoints.
  final bool desktop;

  /// Keep the hidden subtree mounted with focus and animations disabled.
  /// This retains memory and may build a child that starts hidden.
  final bool maintainState;

  const FlexiVisibility({
    this.maintainState = false,
    super.key,
    required this.child,
    this.mobile = true,
    this.tablet = true,
    this.desktop = true,
  });

  @override
  Widget build(BuildContext context) {
    final breakpoint =
        Flexi.of(context, aspect: FlexiAspect.breakpoint).breakpoint;

    final isVisible = switch (breakpoint) {
      FlexiBreakpoint.mobilePortrait ||
      FlexiBreakpoint.mobileLandscape =>
        mobile,
      FlexiBreakpoint.tablet => tablet,
      FlexiBreakpoint.desktop => desktop,
    };

    if (maintainState) {
      return ExcludeFocus(
          excluding: !isVisible,
          child: Visibility(
              visible: isVisible, maintainState: true, child: child));
    }
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    return child;
  }
}
