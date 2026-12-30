/// Aspects that can be used to listen for specific changes in Flexi UI.
///
/// Using these aspects allows widgets to rebuild only when the relevant
/// piece of responsive data changes, improving performance by avoiding
/// unnecessary rebuilds.
enum FlexiAspect {
  /// Width, safe width, horizontal scale inputs and design tokens.
  width,

  /// Height, safe height and vertical scale inputs.
  height,

  /// Listen for changes to the device pixel ratio.
  pixelRatio,

  /// Semantic breakpoint, orientation and target device.
  breakpoint,

  /// Internal aspect used when no explicit aspect is provided.
  /// Used to manage strict mode rebuilds.
  implicit,
}
