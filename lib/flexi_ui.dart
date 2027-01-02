/// Responsive layouts, adaptive grids and fluid sizing for Flutter.
///
/// Place [FlexiConfig] above your app and use [FlexiLayout] to select a page
/// for the available space. Use [ResponsiveLayout] to size individual components
/// and [FlexiSliverGrid] for a scrolling collection. Use [FlexiDisplay] for
/// foldable panes and [FlexiWindow] for host-provided Flutter views.
library flexi_ui;

export 'package:tuple/tuple.dart';

export 'src/config/breakpoint_value.dart';
export 'src/config/device_type_config.dart';
export 'src/config/flexi_design_config.dart';
export 'src/config/flexi_fluid_3.dart';
export 'src/config/responsive_card_config_provider.dart';
export 'src/config/responsive_card_data.dart';
export 'src/config/screen_adaptive_config_provider.dart';
export 'src/config/screen_adaptive_data.dart';
export 'src/constants/constants.dart';
export 'src/constants/flexi_aspect.dart';
export 'src/constants/flexi_breakpoint.dart';
export 'src/extensions/flexi_context_extensions.dart';
export 'src/extensions/flexi_radius_extension.dart';
export 'src/extensions/flexi_safe_scaling.dart';
export 'src/extensions/flexi_stroke_extension.dart';
export 'src/theme/flexi_icon_size.dart';
export 'src/theme/flexi_motion.dart';
export 'src/theme/flexi_spacing.dart';
export 'src/theme/flexi_text_styles.dart';
export 'src/widgets/flexi_accessibility.dart';
export 'src/widgets/flexi_adaptive_nav.dart';
export 'src/widgets/flexi_circle.dart';
export 'src/widgets/flexi_config.dart';
export 'src/widgets/flexi_debug_overlay.dart';
export 'src/widgets/flexi_display.dart';
export 'src/widgets/flexi_grid.dart';
export 'src/widgets/flexi_layout.dart';
export 'src/widgets/flexi_max_width.dart';
export 'src/widgets/flexi_visibility.dart';
export 'src/widgets/responsive_card.dart';
export 'src/widgets/responsive_inherited_model.dart';
export 'src/widgets/responsive_layout.dart';
