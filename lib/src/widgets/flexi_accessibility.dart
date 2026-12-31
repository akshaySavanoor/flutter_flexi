import 'package:flutter/widgets.dart';

/// Reserves space for a tap target (default 48x48). Wrap this widget in a
/// GestureDetector with HitTestBehavior.opaque to make the padding tappable.
class FlexiMinTapTarget extends StatelessWidget {
  final Widget child;
  final double minSize;

  const FlexiMinTapTarget({
    super.key,
    required this.child,
    this.minSize = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minSize,
        minHeight: minSize,
      ),
      child: Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: child,
      ),
    );
  }
}

/// Clamps the text scale factor to prevent extreme overflow on large accessibility settings.
class FlexiTextClamp extends StatelessWidget {
  final Widget child;
  final double maxScaleFactor;

  const FlexiTextClamp({
    super.key,
    required this.child,
    this.maxScaleFactor = 1.3,
  });

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final clampedScale = data.textScaler.clamp(
      maxScaleFactor: maxScaleFactor,
    );

    // Keep the same subtree when the system scale crosses the cap.

    return MediaQuery(
      data: data.copyWith(textScaler: clampedScale),
      child: child,
    );
  }
}
