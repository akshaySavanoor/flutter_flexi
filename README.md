# Flexi UI – Responsive layouts for Flutter

`flexi_ui` is a Flutter package for building responsive layouts on mobile, tablet, desktop and web. Switch from a single list to a split view, adapt a grid to the width of a panel, or scale typography smoothly as a window resizes.

[Live demo](https://akshaysavanoor.github.io/flutter_flexi/) · [Package](https://pub.dev/packages/flexi_ui) · [API reference](https://pub.dev/documentation/flexi_ui/latest/) · [Example app](https://github.com/akshaySavanoor/flutter_flexi/tree/HEAD/example) · [Report an issue](https://github.com/akshaySavanoor/flutter_flexi/issues)

## Install flexi_ui

```sh
flutter pub add flexi_ui
```

Flexi UI requires Flutter 3.16 or later and Dart 3.2 or later. This branch documents 1.4.0 in development. The install command fetches the published release. To try the new features before release, run the example from this checkout. For the latest published API, see [pub.dev](https://pub.dev/packages/flexi_ui).

Upgrading from 1.2.x? Review the [1.3.0 upgrade notes](CHANGELOG.md) for changes to text scaling, grid spacing and unbounded layouts.

## Build a responsive Flutter screen

Wrap the app once in `FlexiConfig`. Read responsive values from a descendant's build context. Paste this example into `lib/main.dart` and resize the window or rotate the device.

```dart
import 'package:flexi_ui/flexi_ui.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const FlexiConfig(child: InboxApp()));

class InboxApp extends StatelessWidget {
  const InboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF253653),
      textStyle: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 16),
      builder: _buildPage,
    );
  }

  static Widget _buildPage(BuildContext context, Widget? child) {
    const list = Center(child: Text('Messages'));
    const detail = Center(child: Text('Select a message'));
    return ColoredBox(
      color: const Color(0xFF253653),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(FlexiSpacing.m(context)),
          child: const FlexiLayout(
            mobile: list,
            tablet: Row(
              children: [
                SizedBox(width: 240, child: list),
                Expanded(child: detail),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

In a Material or Cupertino project, keep your existing app widget. Put `FlexiConfig` above it and use `FlexiLayout` in the page body. The example shows a single list on phones and adds a detail pane on tablets and desktops. Store the selected message above `FlexiLayout` so it survives a layout change.

## See how the layout adapts

The example dashboard uses a side rail on wide windows and bottom navigation on phones. [Open the live demo](https://akshaysavanoor.github.io/flutter_flexi/) to resize it yourself.

![Flutter dashboard with a navigation rail and four metric cards in a wide window](screenshots/dashboard-wide.png)

[View the phone layout with a two-column grid](screenshots/dashboard-phone.png)

## Choose a layout

| What you need | Start with |
| --- | --- |
| Switch between one and two panes | [FlexiLayout](#breakpoints-and-adaptive-navigation) |
| Change navigation or hide optional controls | [FlexiAdaptiveNav and FlexiVisibility](#breakpoints-and-adaptive-navigation) |
| Center a form or limit article width | [FlexiMaxWidth](#forms-dialogs-and-split-views) |
| Fit a card, dialog, sidebar or split view | [Parent constraints](#forms-dialogs-and-split-views) |
| Lay out dashboard tiles or a long catalog | [Responsive grids](#responsive-grids) |
| Adjust padding, typography, icons or dimensions | [Sizing](#screen-and-component-sizing) |
| Split content around a hinge | [FlexiDisplay](#foldable-screens) |
| Host separate Flutter views | [FlexiWindow](#multiple-windows) |
| Handle text scaling and keyboards | [Accessibility and device features](#accessibility-and-device-features) |

## Breakpoints and adaptive navigation

Flexi UI measures the current window in logical pixels. A panel can opt into local measurements. A tall desktop window can use a tablet layout, and a landscape phone can reach the tablet threshold.

| Orientation | Default width | Breakpoint | FlexiLayout branch |
| --- | --- | --- | --- |
| Portrait or square | Below 600 | `mobilePortrait` | `mobile` |
| Portrait or square | 600 or more | `tablet` | `tablet` |
| Landscape | Below 768 | `mobileLandscape` | `mobile` |
| Landscape | 768 to below 1100 | `tablet` | `tablet` |
| Landscape | 1100 or more | `desktop` | `desktop` |

Set `mobilePortraitBreakpoint`, `mobileLandscapeBreakpoint` and `tabletLandscapeBreakpoint` on `FlexiConfig` in strictly increasing order. This is the default `FlexiBreakpointStrategy.orientationAware` policy.

- `FlexiLayout` and `BreakpointValue<T>` fall back from desktop to tablet to mobile. Only mobile is required.
- By default, `FlexiAdaptiveNav` uses mobile navigation in portrait and on small landscape screens. Landscape tablets use `tablet` or fall back to `desktop`. Supply complete page shells when switching between a bottom bar and a side rail.
- `FlexiVisibility(mobile: false, child: filters)` removes the filters from the mobile tree. Keep important state outside the hidden child.
- `context.flexi.deviceType` reports the configured design target. Use `context.flexi.breakpoint` or `isMobile`, `isTablet` and `isDesktop` for the current layout.

### Width-only layouts

For a tablet in portrait or a tall desktop window, select a layout by available width. The same rule works inside a locally constrained panel.

```dart
Widget adaptivePage(Widget page) => FlexiConfig(
  breakpointStrategy: FlexiBreakpointStrategy.widthOnly,
  mobilePortraitBreakpoint: 600,
  tabletLandscapeBreakpoint: 1100,
  child: page,
);
```

Widths below 600 use the mobile branch, widths from 600 to below 1100 use tablet, and 1100 or above uses desktop. Mobile breakpoint names still reflect orientation. The landscape phone threshold remains the middle anchor for fluid sizing. Tablet navigation uses the tablet widget in either orientation and falls back to desktop.

### Keep a draft while hiding a panel

```dart
Widget filters(Widget editor) => FlexiVisibility(
  mobile: false,
  maintainState: true,
  child: editor,
);
```

Hidden children stay mounted, retain memory and cannot take focus. Flutter tickers pause while hidden. Timers and streams continue, so use the default `false` for disposable views. For state shared by different `FlexiLayout` branches, keep it above the layout.

### Values by breakpoint

For a discrete change such as the number of actions on a toolbar, use a typed value.

```dart
final visibleActions = const BreakpointValue<int>(
  mobile: 2,
  tablet: 4,
  desktop: 6,
).v(context);
```

## Foldable screens

Use `FlexiDisplay` for a window that may have a hinge or a half-open fold. Place it below `FlexiConfig` and `Directionality` in a full-window route. Put `SafeArea` and any `Scaffold` inside each pane. For a sidebar or a dialog, use [parent constraints](#forms-dialogs-and-split-views) instead.

```dart
Widget inbox(Widget messages, Widget details) {
  return FlexiDisplay(
    builder: (context, index, count, bounds) {
      if (count == 1) {
        return SafeArea(
          child: FlexiLayout(
            mobile: messages,
            tablet: Row(children: [
              Expanded(child: messages),
              Expanded(child: details),
            ]),
          ),
        );
      }
      return SafeArea(
        child: switch (index) {
          0 => messages,
          1 => details,
          _ => const SizedBox.shrink(),
        },
      );
    },
  );
}
```

- A vertical hinge puts messages on the leading side, including the right side in Arabic. A horizontal fold puts them above the details. A flat, zero-width fold keeps one pane.
- Each builder receives its zero-based index, pane count and rectangle in window coordinates. `context.flexi` and `MediaQuery.sizeOf(context)` report the pane size. Design settings and breakpoints come from the enclosing config.
- Only full-span barriers split the window. Cutouts stay in the local media data. Keep selections, controllers and drafts above the display if they must survive folding. A pane may be removed.
- Use `FlexiDisplay.panesOf(MediaQuery.of(context), Directionality.of(context))` to inspect rectangles without building a layout.

## Multiple windows

A normal app already has a view. Wrap the app with `FlexiConfig` and Flutter will report resizes, including split-screen changes. When a host supplies multiple Flutter views, mount one `FlexiWindow` per view under a `ViewCollection` using `runWidget`.

```dart
import 'dart:ui' show FlutterView;

Widget windows(Iterable<FlutterView> views) {
  return ViewCollection(
    views: [
      for (final view in views)
        FlexiWindow(
          key: ObjectKey(view),
          view: view,
          breakpointStrategy: FlexiBreakpointStrategy.widthOnly,
          child: const InboxApp(),
        ),
    ],
  );
}
```

This snippet reuses `InboxApp` from the first example. Supply a nonempty view list, rebuild it when the host adds or removes views, and keep a stable key per view. The host creates the operating system windows. Each window has its own size, pixel ratio and responsive subscriptions. Avoid wrapping an existing `runApp` root in another view.

## Forms, dialogs and split views

Use `FlexiMaxWidth(maxWidth: 560, child: form)` inside a scrollable page to keep fields readable on wide screens. Use `Expanded` or `SizedBox` to give a pane a finite width.

When a pane needs its own breakpoints, put a nested `FlexiConfig` inside the pane. It uses each bounded parent dimension and falls back to the window for an unbounded axis. A nested config has its own defaults. Pass your custom settings again if they should match the outer config.

```dart
Widget buildPane(Widget compact, Widget expanded) {
  return FlexiConfig(
    useParentConstraints: true,
    child: FlexiLayout(mobile: compact, tablet: expanded),
  );
}
```

When only the contents of a component should scale, use `ResponsiveLayout` or its convenience wrapper `ResponsiveCard`. The target dimensions describe the design. The parent determines the actual size.

```dart
Widget buildPreview() {
  return SizedBox(
    width: 240,
    height: 160,
    child: ResponsiveCard(
      targetWidth: 360,
      targetHeight: 240,
      child: Builder(
        builder: (context) => Center(
          child: SizedBox(
            width: 90.fw(context),
            height: 60.fh(context),
            child: const ColoredBox(color: Color(0xFF2563EB)),
          ),
        ),
      ),
    ),
  );
}
```

With those constraints the inner box measures 60 × 40. The `Builder` supplies a context below the card. An unbounded axis uses a scale of one. Give the card a finite height if it must scale vertically inside a list.

With `useParentConstraints: true`, safe blocks inherit window padding only on axes that span the window. A centered panel narrower than the window uses its entire width. For a panel that overlaps a cutout, pass the overlap in local coordinates, for example `safePadding: const EdgeInsets.only(left: 12)`. This replaces the inherited padding on both axes.

## Responsive grids

Use `FlexiGrid` for a small set of widgets inside a scrolling page. It sizes itself to its contents and disables its own scrolling. Inside an `AlertDialog`, set `scrollable: true` if the rows may exceed the available height.

```dart
Widget buildSummary(List<Widget> tiles) {
  return FlexiGrid(
    minItemWidth: 180,
    spacing: 12,
    childAspectRatio: 1.5,
    children: tiles,
  );
}
```

### Long lists and catalogs

Use `FlexiSliverGrid` inside a vertical `CustomScrollView` to build tiles as they approach the viewport. Combine it with `SliverPadding`, headers and lists in one scroll view. Put the scroll view in `Expanded` when it is a child of a `Column`.

```dart
Widget buildCatalog(List<String> products) {
  return CustomScrollView(
    slivers: [
      SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: FlexiSliverGrid(
          minItemWidth: 180,
          spacing: 12,
          itemCount: products.length,
          itemBuilder: (context, index) => Center(
            child: Text(products[index], maxLines: 2),
          ),
        ),
      ),
    ],
  );
}
```

The grid accounts for gaps and keeps one column when the pane is narrower than a tile. The aspect ratio is width divided by height. For variable-height content such as long translated descriptions, consider a list.

## Screen and component sizing

Use a local helper during build when several values share the same context.

```dart
Widget panel(BuildContext context, Widget child) {
  final size = context.flexi;
  return SizedBox(
    width: size.w(0.8),
    child: Padding(
      padding: EdgeInsets.symmetric(
        horizontal: size.aw(12, 32),
        vertical: size.rh(8),
      ),
      child: child,
    ),
  );
}
```

The helper supports `w`, `h`, `rw`, `rh`, `aw`, `ah`, `fw`, `fh` and `fs`. Each method uses the same calculations and subscriptions as the numeric extension. Keep the helper local to the build method.

Use normal Flutter constraints for structure. Choose one scaling method for each dimension.

| Expression | Meaning |
| --- | --- |
| `0.5.w(context)`, `0.25.h(context)` | Half the available screen width or one quarter of its height. The input is a fraction. |
| `24.rw(context)`, `48.rh(context)` | Scale a design measurement by width or height. |
| `12.aw(24, context)`, `8.ah(20, context)` | Interpolate between two bounds along one axis. |
| `24.fw(context)`, `24.fh(context)` | Scale relative to the nearest responsive card or layout. Fall back to the screen design ratio. |
| `24.fs(context)` | Use the smaller local scale to preserve shape. Outside a card, scale by width relative to the minimum design width. |
| `12.fr(context)`, `1.fStroke(context)` | Scale corner radii and strokes more slowly than the layout. |
| `const Tuple2(3, 4).d(context)` | Scale the diagonal length of a design rectangle. |

The default design range is 360 × 480 to 1440 × 1024. Set `designMinWidth`, `designMinHeight`, `designMaxWidth` and `designMaxHeight` on `FlexiConfig` to match your designs. The default `TargetDeviceType.mobilePortrait` uses the minimum dimensions for `rw` and `rh`. The desktop target uses the maximum dimensions.

For a smooth value across three widths, use `FlexiFluid3`. Its default anchors are 360, 768 and 1440. These correspond to the minimum design width, landscape mobile breakpoint and maximum design width. If the middle anchor falls on or outside either endpoint, Flexi UI interpolates directly between the mobile and desktop values.

```dart
final gutter = const FlexiFluid3(
  mobile: 12,
  tablet: 20,
  desktop: 32,
).resolve(context);
```

### Consistent styles

| Helper | Available values |
| --- | --- |
| `FlexiSpacing.m(context)` | `xs`, `s`, `m`, `l`, `xl`, `xxl` |
| `FlexiTextStyles.body(context)` | `h1`, `h2`, `h3`, `body`, `small` |
| `FlexiIconSize.m(context)` | `s`, `m`, `l` |
| `FlexiMotion.durationShort(context)` | `durationShort`, `durationMedium`, `durationLong` |

Pass `FlexiSpacingConfig`, `FlexiTypographyConfig` and `FlexiIconConfig` to the `spacing`, `typography` and `icons` parameters on `FlexiConfig`. For a circular element, use `FlexiCircle(size: 40, child: avatar)`.

## Accessibility and device features

- **Reduced motion**. All three `FlexiMotion` durations return `Duration.zero` when Flutter reports disabled animations. Resolve the duration during build so the widget responds to changes. For repeating animations, stop the controller when motion is disabled.

- **Large text**. Let text wrap and allow controls to grow. `FlexiTextStyles` returns base font sizes. Flutter's `Text` applies the system scale. Pass `MediaQuery.textScalerOf(context)` explicitly to a custom `TextPainter`. Limit `FlexiTextClamp` to individual elements where a cap is justified.
- **Touch and keyboard**. `FlexiMinTapTarget` reserves 48 × 48 by default. Put an opaque gesture detector outside it to include the padding in hit testing. Prefer standard buttons for built-in focus, semantics and keyboard activation.
- **Insets and keyboards**. Use `SafeArea` for cutouts, a scrollable form for small windows, and `MediaQuery.viewInsetsOf(context).bottom` for custom keyboard-aware panels. Avoid applying the same inset twice.
- **Localization**. Use directional padding and alignment. Test translated labels at 200% text size with a screen reader. See [foldable screens](#foldable-screens) for reading order across a hinge.
- **Platform conventions**. Choose Material or Cupertino controls, pointer interactions, focus order and shortcuts in the app. Respect reduced motion with `MediaQuery.disableAnimationsOf(context)`. Use directional padding and alignment for right-to-left languages.

## Rebuilds and troubleshooting

| Need | API | Updates |
| --- | --- | --- |
| Render several metrics | `Flexi.watch(context)` | All configuration changes |
| Choose a layout | `Flexi.watch(context, aspect: FlexiAspect.breakpoint)` | Breakpoint, strategy, orientation or target changes |
| Measure one axis | `Flexi.widthOf(context)` or `Flexi.heightOf(context)` | Corresponding axis and scaling inputs |
| Inspect the current size in a callback | `Flexi.read(context)` | No subscription |

```dart
Widget widthLabel(BuildContext context) {
  final width = Flexi.widthOf(context);
  return GestureDetector(
    onTap: () => debugPrint(Flexi.read(context).breakpoint.name),
    child: Text('Panel width ${width.round()}'),
  );
}
```

`Flexi.read` returns a snapshot. Read again when you need the latest value. Existing `Flexi.of(context)` behavior is unchanged.

Read values close to the widget that uses them. `context.flexi.screenWidth`, `screenHeight`, `screenSize`, `orientation` and `devicePixelRatio` subscribe to the corresponding layout data.

| Symptom | What to check |
| --- | --- |
| `FlexiConfig not found` | Read from a descendant. Use a `Builder` when creating the config and reading its values in one widget. |
| A value stays unchanged after resizing | Use a context helper or `Flexi.of(context, aspect: FlexiAspect.width)`. An unqualified `Flexi.of(context)` does not subscribe to updates by default. |
| Too many rebuilds | Keep `allowImplicitRebuilds` off. Avoid `FlexiConfig.of(context)` when only one measurement is needed. Reuse constant children and configuration objects. |
| A card follows the whole window | Use `fw` and `fh` below a `ResponsiveLayout`, or use a nested config for local breakpoints. |
| A screen overflows | Check constraints, text scale and translations. Use `Flexible`, `Wrap` or scrolling where content needs more space. |

Set `showDebugOverlay: true` on `FlexiConfig` to inspect size, orientation, breakpoint, scale and pixel ratio in debug or profile mode. Test your layouts just below and above each threshold, in split screen, with large text and with the keyboard open.

## Examples and support

The [included example](example/README.md) contains a dashboard, list and detail views, a form, split panes and a settings playground. It requires Flutter 3.47+ and Dart 3.13+. The [standalone demo](https://github.com/akshaySavanoor/Flexi-UI-Demo) is maintained separately.

When reporting a layout issue, include the Flutter version, window and parent dimensions, text scale and a minimal widget tree that reproduces it.

[MIT license](LICENSE)
