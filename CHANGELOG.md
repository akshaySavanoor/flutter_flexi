# Changelog

## 1.4.0 (Unreleased)

### Adaptive layouts

- Use `FlexiDisplay` to lay out panes around a full-height hinge or a full-width fold. Each pane receives local measurements, insets and reading order.
- Use `FlexiWindow` with a host-provided Flutter view for independent window sizing. Existing single-window apps keep their current setup.

### Developer experience and accessibility

- Use `Flexi.watch` to subscribe, `Flexi.read` for a snapshot and `Flexi.widthOf` or `Flexi.heightOf` for one axis. Existing `Flexi.of` calls retain their behavior.
- Access sizing methods through `context.flexi`, including local card scaling.
- Opt into `FlexiBreakpointStrategy.widthOnly` for consistent layout and navigation tiers across orientations. Try the switch in the example settings.
- Keep hidden children mounted with `FlexiVisibility.maintainState`. Hidden children lose focus and their tickers pause.
- `FlexiMotion` now returns zero durations when the platform disables animations.
- Invalid design dimensions and breakpoint thresholds now produce descriptive errors in release builds. Missing configuration errors include setup guidance.

### Testing and performance

- Added automated checks for API changes, README examples, RTL layouts, large text, tap targets and window resizing.
- Added a reproducible grid benchmark and post-collection heap checks to the repository.

## 1.3.2 (2026-12-31)

- Preserve text field state when accessibility text scaling crosses the `FlexiTextClamp` limit.
- Support `FlexiGrid` as direct `AlertDialog` content during intrinsic width measurement.
- Apply window padding only along full-window axes in parent-constrained layouts. Use `FlexiConfig.safePadding` to specify local insets for edge panels.
- Avoid rebuilding consumers when spacing, typography or icon settings are recreated with equivalent values.
- Fix interpolation for fractional width ranges and tablet anchors outside the design range.
- Preserve app text direction under the debug overlay and show scales for the configured design target.

## 1.3.1 (2026-12-31)

- Applied Dart formatting to ten library files. The public API and runtime behavior are unchanged.

## 1.3.0 (2026-12-31)

### Upgrade notes

- The library requires Flutter 3.16 or later and Dart 3.2 or later for the text scaling APIs.
- `FlexiTextStyles` now returns base font sizes. Flutter's `Text` applies the system scale once. If you read `fontSize` for custom painting, pass the current `TextScaler` to your text layout code.
- `FlexiGrid` includes spacing when calculating how many columns fit. Grids with nonzero spacing may show fewer columns at the same width.
- On an unbounded axis, `ResponsiveLayout` and `ResponsiveCard` use the target dimension, giving that axis a scale of one. Nested `FlexiConfig` instances retain the bounded dimension and use the window size for the other.

### Added

- Added phone and desktop screenshots to the package listing and updated the web demo title, description and link previews.
- `FlexiSliverGrid` builds tiles on demand inside a vertical `CustomScrollView`. It adapts to the available width after padding and supports keyed children that change order.
- The README now includes a runnable example and guidance for split views, forms, grids, foldables and accessibility.

### Fixed

- Size helpers now update when design dimensions, target device, safe padding or card targets change without a window resize.
- Orientation and navigation update when only the window height changes. Wide portrait layouts consistently use the tablet breakpoint.
- Spacing, icon and typography helpers respond to token changes. Height-only changes no longer rebuild icon consumers.
- `FlexiConfig` listens to specific window measurements to avoid unnecessary updates.
- Local build caches and generated environment files are excluded from package archives.

### Example app

- Migrated to `material_ui`. The example requires Flutter 3.47 or later and Dart 3.13 or later.
- Updated the Android build to Gradle 9.9.4, Android Gradle Plugin 9.3.1 and Java 17 with built-in Kotlin.
- Fixed a narrow dashboard overflow, disposed the settings controller on unmount and prevented invalid breakpoint combinations.
- Removed the web app's portrait orientation preference.

## 1.2.4

- Added the live demo link to the README.

## 1.2.3

- Added a settings playground for design dimensions, breakpoints and the debug overlay.
- Added a split-view example with independent constraints for each pane.
- Updated the example documentation.

## 1.2.2

- Expanded the README with examples for scaling, adaptive widgets, design tokens, accessibility and configuration. No API changes.

## 1.2.1

- Documented the sizing extensions, parent-based layouts, visual scaling, design tokens, rebuild behavior and troubleshooting.

## 1.2.0

- Kept `FlexiGrid` on a grid layout when the available width is unbounded. It uses the window width as a fallback.
- Added orientation, pixel ratio, width and height getters to `context.flexi`.
- Guarded interpolation against division by zero.
- Added dashboard, list-detail, form and diagnostics examples and tests for scoped rebuilds.

## 1.1.0

### Breaking changes

- `Flexi.of` and `FlexiInheritedWidget.of` accept `FlexiAspect` values in place of strings.
- Calls without an aspect no longer subscribe to updates by default. Use a context helper, specify an aspect or enable `allowImplicitRebuilds`.

### Added

- Added `FlexiBreakpoint`, `context.flexi` and a debug overlay for inspecting responsive values.
- Added `useParentConstraints` to derive size and orientation from a local container.

## 1.0.0

### Breaking changes

- Replaced the static `ScreenAdaptiveConfig` and `ResponsiveCardConfig` singletons with an `InheritedModel` and scoped dependencies.

### Added

- Added fluid width and height interpolation, `BreakpointValue<T>`, pixel ratio support and constant constructors.
- Restored and documented `DeviceTypeConfig` and `ScreenInfo`.
- Removed the core scaling dependency on `LayoutBuilder`.

## 0.1.0

- Introduced responsive widgets, adaptive text sizing, orientation handling and responsive card configuration.

## 0.0.9

- Simplified imports in `screen_adaptive_config_provider`.

## 0.0.8

- Updated `screen_adaptive_config`.

## 0.0.7

- Added a feature demo.

## 0.0.6

- Simplified imports.

## 0.0.5

- Updated the `tuple` dependency and example app.

## 0.0.4

- Updated the README.

## 0.0.3

- Fixed formatting.

## 0.0.2

- Updated the documentation, README and package metadata.
