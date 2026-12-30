import 'package:flutter/widgets.dart';

import '../../flexi_ui.dart';

/// An [InheritedModel] that provides [ResponsiveCardData] to its descendants.
///
/// This allows widgets to subscribe to changes in responsive configuration.
/// Using [InheritedModel] allows for granular rebuilds, though in this specific case,
/// width and height changes usually happen together.
class ResponsiveInheritedModel extends InheritedModel<FlexiAspect> {
  final ResponsiveCardData data;

  const ResponsiveInheritedModel({
    super.key,
    required this.data,
    required super.child,
  });

  static ResponsiveCardData? of(BuildContext context, {FlexiAspect? aspect}) {
    return InheritedModel.inheritFrom<ResponsiveInheritedModel>(context,
            aspect: aspect)
        ?.data;
  }

  @override
  bool updateShouldNotify(ResponsiveInheritedModel oldWidget) {
    return data != oldWidget.data;
  }

  @override
  bool updateShouldNotifyDependent(
    ResponsiveInheritedModel oldWidget,
    Set<FlexiAspect> dependencies,
  ) {
    if (dependencies.contains(FlexiAspect.width) &&
        (data.currentParentWidth != oldWidget.data.currentParentWidth ||
            data.targetParentWidth != oldWidget.data.targetParentWidth)) {
      return true;
    }
    if (dependencies.contains(FlexiAspect.height) &&
        (data.currentParentHeight != oldWidget.data.currentParentHeight ||
            data.targetParentHeight != oldWidget.data.targetParentHeight)) {
      return true;
    }
    // If no specific aspect is requested, rebuild on any data change
    if (dependencies.isEmpty || dependencies.contains(FlexiAspect.implicit)) {
      return data != oldWidget.data;
    }
    return false;
  }
}
