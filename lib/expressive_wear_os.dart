import 'package:expressive_wear_os/expressive_wear_os_platform_interface.dart';

// Buttons & Selection Controls
export 'src/buttons/expressive_avatar_button.dart';
export 'src/buttons/expressive_button.dart';
export 'src/buttons/expressive_compact_button.dart';
export 'src/buttons/expressive_edge_button.dart';
export 'src/buttons/expressive_icon_button.dart';
export 'src/buttons/expressive_image_button.dart';
export 'src/buttons/expressive_loading_button.dart';
export 'src/buttons/expressive_selection_buttons.dart';
export 'src/buttons/expressive_selection_controls.dart';
export 'src/buttons/expressive_text_button.dart';
export 'src/buttons/expressive_toggle_buttons.dart';
// Cards
export 'src/cards/expressive_card.dart';
export 'src/cards/expressive_content_cards.dart';
export 'src/cards/expressive_data_card.dart';
export 'src/cards/expressive_graph_data_card.dart';
// Charts
export 'src/charts/expressive_arc_progress_indicator.dart';
export 'src/charts/expressive_chart.dart';
// Controls
export 'src/controls/expressive_picker.dart';
export 'src/controls/expressive_slider.dart';
export 'src/controls/expressive_stepper.dart';
export 'src/controls/expressive_swipe_to_reveal.dart';
// Foundation
export 'src/foundation/expressive_avatar.dart';
export 'src/foundation/expressive_breakpoints.dart';
export 'src/foundation/expressive_colors.dart';
export 'src/foundation/expressive_interactive_surface.dart';
export 'src/foundation/expressive_motion.dart';
export 'src/foundation/expressive_placeholder.dart';
export 'src/foundation/expressive_rotary_input.dart';
export 'src/foundation/expressive_shape_library.dart';
export 'src/foundation/expressive_shapes.dart';
export 'src/foundation/expressive_typography.dart';
export 'src/foundation/expressive_wear_theme.dart';
// Indicators
export 'src/indicators/expressive_level_indicator.dart';
export 'src/indicators/expressive_linear_progress_indicator.dart';
export 'src/indicators/expressive_page_indicator.dart';
// Localization
export 'src/l10n/generated/expressive_localizations.dart';
// Layout
export 'src/layout/expressive_bottom_label.dart';
export 'src/layout/expressive_button_group.dart';
export 'src/layout/expressive_tile_header.dart';
export 'src/layout/expressive_tile_scaffold.dart';
// Media
export 'src/media/expressive_media_player.dart';
// Messages
export 'src/messages.g.dart'
    show ExpressiveHapticType, ExpressiveRotaryHapticType;
// Models
export 'src/models/models.dart';
// Overlays & Dialogs
export 'src/overlays/expressive_confirmation_overlay.dart';
export 'src/overlays/expressive_dialog.dart';
// Scroll
export 'src/scroll/expressive_list_view.dart';
export 'src/scroll/expressive_scroll_edge_button.dart';
export 'src/scroll/expressive_scroll_item.dart';
export 'src/scroll/expressive_scrollbar.dart';
// Text & TimeText
export 'src/text/expressive_text.dart';
export 'src/text/expressive_time_text.dart';
// Theme, Fonts & Languages
export 'src/theme/theme.dart';

/// Platform entry point for native Wear OS features of `expressive_wear_os`.
class ExpressiveWearOs {
  /// Returns the host platform version string.
  Future<String?> getPlatformVersion() {
    return ExpressiveWearOsPlatform.instance.getPlatformVersion();
  }
}
