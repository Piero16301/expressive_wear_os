import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';

// Buttons
export 'src/buttons/expressive_avatar_button.dart';
export 'src/buttons/expressive_button.dart';
export 'src/buttons/expressive_edge_button.dart';
export 'src/buttons/expressive_icon_button.dart';
export 'src/buttons/expressive_image_button.dart';
export 'src/buttons/expressive_text_button.dart';
// Cards
export 'src/cards/expressive_content_cards.dart';
export 'src/cards/expressive_data_card.dart';
export 'src/cards/expressive_graph_data_card.dart';
// Charts
export 'src/charts/expressive_arc_progress_indicator.dart';
export 'src/charts/expressive_chart.dart';
// Foundation
export 'src/foundation/expressive_breakpoints.dart';
export 'src/foundation/expressive_colors.dart';
export 'src/foundation/expressive_interactive_surface.dart';
export 'src/foundation/expressive_motion.dart';
export 'src/foundation/expressive_shapes.dart';
export 'src/foundation/expressive_typography.dart';
export 'src/foundation/expressive_wear_theme.dart';
// Layout
export 'src/layout/expressive_bottom_label.dart';
export 'src/layout/expressive_button_group.dart';
export 'src/layout/expressive_tile_header.dart';
export 'src/layout/expressive_tile_scaffold.dart';
// Messages
export 'src/messages.g.dart' show ExpressiveRotaryHapticType;
// Scroll
export 'src/scroll/expressive_scroll_edge_button.dart';
export 'src/scroll/expressive_scroll_item.dart';
export 'src/scroll/expressive_scrollbar.dart';

/// Platform entry point for native Wear OS features of `expressive_wear_os`.
class ExpressiveWearOs {
  /// Returns the host platform version string.
  Future<String?> getPlatformVersion() {
    return ExpressiveWearOsPlatform.instance.getPlatformVersion();
  }
}
