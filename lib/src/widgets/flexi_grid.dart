import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A responsive grid that automatically adjusts the number of columns based on available width.
///
/// [FlexiGrid] maintains a consistent grid layout and respects [childAspectRatio]
/// across all parent constraints, including dialogs and scroll views.
///
/// **Note**: [FlexiGrid] is recommended for small-to-medium item counts. For large,
/// scroll-heavy grids, use [FlexiSliverGrid] in a [CustomScrollView].
class FlexiGrid extends StatelessWidget {
  final double minItemWidth;
  final double spacing;
  final List<Widget> children;
  final double childAspectRatio;

  const FlexiGrid({
    super.key,
    required this.minItemWidth,
    this.spacing = 0.0,
    this.childAspectRatio = 1.0,
    required this.children,
  })  : assert(minItemWidth > 0 && minItemWidth < double.infinity),
        assert(spacing >= 0 && spacing < double.infinity),
        assert(childAspectRatio > 0 && childAspectRatio < double.infinity);

  @override
  Widget build(BuildContext context) {
    return _GridWidth(
        preferred: children.isEmpty
            ? minItemWidth
            : children.length * minItemWidth + (children.length - 1) * spacing,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;

            final grid = GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _columnCount(width, minItemWidth, spacing),
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspectRatio,
              ),
              itemCount: children.length,
              itemBuilder: (context, index) => children[index],
            );

            // If parent width was infinite, we must constrain the child to our
            // safeWidth so GridView can calculate its item sizes.
            return constraints.maxWidth.isFinite
                ? grid
                : SizedBox(width: width, child: grid);
          },
        ));
  }
}

// A row of n cells has n - 1 gaps. Keep a single cell in narrow panes.
// AlertDialog requests intrinsic width before assigning real constraints.
// Keep this query out of LayoutBuilder and its lazy viewport.
class _GridWidth extends SingleChildRenderObjectWidget {
  const _GridWidth({required this.preferred, required super.child});

  final double preferred;

  @override
  _GridWidthBox createRenderObject(BuildContext context) =>
      _GridWidthBox(preferred);

  @override
  void updateRenderObject(BuildContext context, _GridWidthBox renderObject) {
    renderObject.preferred = preferred;
  }
}

class _GridWidthBox extends RenderProxyBox {
  _GridWidthBox(this._preferred);

  double _preferred;
  set preferred(double value) {
    if (value == _preferred) return;
    _preferred = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _preferred;

  @override
  double computeMaxIntrinsicWidth(double height) => _preferred;
}

int _columnCount(double width, double minimum, double gap) {
  final count = ((width + gap) / (minimum + gap)).floor();
  return count < 1 ? 1 : count;
}

/// A lazy grid for a vertical [CustomScrollView].
///
/// The column count follows the space left after any [SliverPadding].
/// With less than [minItemWidth] available, a single column fits the viewport.
/// The enclosing scroll view owns scrolling and controls the cache extent.
class FlexiSliverGrid extends StatelessWidget {
  /// Preferred minimum tile width in logical pixels.
  final double minItemWidth;

  /// Gap between adjacent rows and columns.
  final double spacing;

  /// Tile width divided by tile height.
  final double childAspectRatio;

  /// Number of tiles in the grid.
  final int itemCount;

  /// Builds tiles as they enter the viewport or its cache.
  final IndexedWidgetBuilder itemBuilder;

  /// Maps keys to new indices when items move in a stateful grid.
  final ChildIndexGetter? findChildIndexCallback;

  const FlexiSliverGrid({
    super.key,
    required this.minItemWidth,
    required this.itemCount,
    required this.itemBuilder,
    this.spacing = 0,
    this.childAspectRatio = 1,
    this.findChildIndexCallback,
  })  : assert(itemCount >= 0),
        assert(minItemWidth > 0 && minItemWidth < double.infinity),
        assert(spacing >= 0 && spacing < double.infinity),
        assert(childAspectRatio > 0 && childAspectRatio < double.infinity);

  @override
  Widget build(BuildContext context) => SliverGrid(
        delegate: SliverChildBuilderDelegate(
          itemBuilder,
          childCount: itemCount,
          findChildIndexCallback: findChildIndexCallback,
        ),
        gridDelegate:
            _AdaptiveGridDelegate(minItemWidth, spacing, childAspectRatio),
      );
}

class _AdaptiveGridDelegate extends SliverGridDelegate {
  const _AdaptiveGridDelegate(this.minimum, this.gap, this.ratio);

  final double minimum;
  final double gap;
  final double ratio;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: _columnCount(constraints.crossAxisExtent, minimum, gap),
      crossAxisSpacing: gap,
      mainAxisSpacing: gap,
      childAspectRatio: ratio,
    ).getLayout(constraints);
  }

  @override
  bool shouldRelayout(_AdaptiveGridDelegate oldDelegate) =>
      minimum != oldDelegate.minimum ||
      gap != oldDelegate.gap ||
      ratio != oldDelegate.ratio;
}
