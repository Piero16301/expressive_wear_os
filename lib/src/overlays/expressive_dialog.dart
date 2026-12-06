import 'package:expressive_wear_os/src/buttons/expressive_button.dart';
import 'package:expressive_wear_os/src/buttons/expressive_edge_button.dart';
import 'package:expressive_wear_os/src/buttons/expressive_icon_button.dart';
import 'package:expressive_wear_os/src/foundation/expressive_colors.dart';
import 'package:expressive_wear_os/src/foundation/expressive_interactive_surface.dart';
import 'package:expressive_wear_os/src/foundation/expressive_shapes.dart';
import 'package:expressive_wear_os/src/foundation/expressive_wear_theme.dart';
import 'package:expressive_wear_os/src/l10n/expressive_localizations_helper.dart';
import 'package:expressive_wear_os/src/scroll/expressive_scrollbar.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Bottom action layout options matching the official Wear OS Figma `Dialog`
/// component (`Edge Option=...`).
enum ExpressiveDialogActionStyle {
  /// Bottom edge-hugging confirm button (`Edge Button`).
  edgeButton,

  /// Pair of angled cancel / confirm buttons (`Double Angled Button`).
  doubleAngled,

  /// Pair of circular icon buttons (`Double Button Fixed / Sml`).
  doubleIcon,

  /// Pair of stacked pill buttons (`Double Button Stack`).
  doubleStack,

  /// Single small circular confirm button (`Single Button Sml`).
  singleIcon,

  /// No bottom action area (`None`).
  none,
}

/// Pair of symmetrically angled dismiss / confirm buttons
/// (`.Base-Atom-Button-Angled` in the official Wear OS Figma kit).
class ExpressiveAngledButtonPair extends StatelessWidget {
  const new({
    required this.onDismiss,
    required this.onConfirm,
    this.dismissIcon = HugeIcons.strokeRoundedCancel01,
    this.confirmIcon = HugeIcons.strokeRoundedTick01,
    this.confirmRole = ExpressiveColorRole.primary,
    this.size = 56,
    super.key,
  });

  final VoidCallback? onDismiss;
  final VoidCallback? onConfirm;
  final List<List<dynamic>> dismissIcon;
  final List<List<dynamic>> confirmIcon;
  final ExpressiveColorRole confirmRole;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = ExpressiveWearTheme.of(context);
    final l10n = resolveExpressiveLocalizations(context);
    final dismissColors = ExpressiveColors.of(
      context,
      variant: ExpressiveVariant.tonal,
    );
    final confirmColors = ExpressiveColors.of(context, role: confirmRole);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left dismiss button: upright rounded square matching Figma Dialog.
        ExpressiveInteractiveSurface(
          backgroundColor: dismissColors.container,
          foregroundColor: dismissColors.content,
          radius: tokens.shapes.medium,
          pressedRadius: tokens.shapes.small,
          onTap: onDismiss,
          width: size,
          height: size,
          semanticLabel: l10n.dialogCancel,
          child: Center(
            child: HugeIcon(
              icon: dismissIcon,
              color: dismissColors.content,
              size: 24,
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Right confirm button: angled pill following the bottom-right curve
        // (`.Base-Atom-Button-Angled` in Figma) with an upright checkmark.
        Transform.rotate(
          angle: -0.72,
          child: ExpressiveInteractiveSurface(
            backgroundColor: confirmColors.container,
            foregroundColor: confirmColors.content,
            radius: ExpressiveShapes.full,
            pressedRadius: tokens.shapes.medium,
            onTap: onConfirm,
            width: size * 1.12,
            height: size * 0.90,
            semanticLabel: l10n.dialogConfirm,
            child: Center(
              child: Transform.rotate(
                angle: 0.72,
                child: HugeIcon(
                  icon: confirmIcon,
                  color: confirmColors.content,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-screen Material 3 Expressive Wear OS dialog (`Dialog` in the official
/// Figma kit) supporting scrolling or fixed layouts, top icon/title/body,
/// middle custom content (lists, toggles, progress), and all Figma bottom
/// action patterns.
class ExpressiveAlertDialog extends StatefulWidget {
  const new({
    required this.title,
    this.message,
    this.icon,
    this.iconData,
    this.content,
    this.scrollable = true,
    this.scrollController,
    this.bodyTextAlign = TextAlign.center,
    this.actionStyle = ExpressiveDialogActionStyle.doubleAngled,
    this.onConfirm,
    this.onDismiss,
    this.confirmLabel,
    this.dismissLabel,
    this.confirmIcon = HugeIcons.strokeRoundedTick01,
    this.dismissIcon = HugeIcons.strokeRoundedCancel01,
    this.confirmRole = ExpressiveColorRole.primary,
    this.backgroundColor,
    super.key,
  });

  final String title;
  final String? message;
  final Widget? icon;
  final IconData? iconData;
  final Widget? content;
  final bool scrollable;

  /// Optional external [ScrollController] used when [scrollable] is true.
  final ScrollController? scrollController;
  final TextAlign bodyTextAlign;
  final ExpressiveDialogActionStyle actionStyle;
  final VoidCallback? onConfirm;
  final VoidCallback? onDismiss;
  final String? confirmLabel;
  final String? dismissLabel;
  final List<List<dynamic>> confirmIcon;
  final List<List<dynamic>> dismissIcon;
  final ExpressiveColorRole confirmRole;
  final Color? backgroundColor;

  @override
  State<ExpressiveAlertDialog> createState() => _ExpressiveAlertDialogState();
}

class _ExpressiveAlertDialogState extends State<ExpressiveAlertDialog> {
  ScrollController? _internalController;

  ScrollController get _controller =>
      widget.scrollController ?? (_internalController ??= ScrollController());

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  Widget _buildActions(BuildContext context) {
    final l10n = resolveExpressiveLocalizations(context);
    final resolvedConfirmLabel = widget.confirmLabel ?? l10n.dialogOk;
    final resolvedDismissLabel = widget.dismissLabel ?? l10n.dialogCancel;
    return switch (widget.actionStyle) {
      ExpressiveDialogActionStyle.edgeButton => ExpressiveEdgeButton(
        label: resolvedConfirmLabel,
        variant: ExpressiveVariant.filled,
        role: widget.confirmRole,
        onPressed: widget.onConfirm,
      ),
      ExpressiveDialogActionStyle.doubleAngled => ExpressiveAngledButtonPair(
        onDismiss: widget.onDismiss,
        onConfirm: widget.onConfirm,
        dismissIcon: widget.dismissIcon,
        confirmIcon: widget.confirmIcon,
        confirmRole: widget.confirmRole,
      ),
      ExpressiveDialogActionStyle.doubleIcon => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExpressiveIconButton(
            icon: HugeIcon(icon: widget.dismissIcon),
            sizePreset: ExpressiveIconButtonSize.standard,
            onPressed: widget.onDismiss,
          ),
          const SizedBox(width: 12),
          ExpressiveIconButton(
            icon: HugeIcon(icon: widget.confirmIcon),
            sizePreset: ExpressiveIconButtonSize.standard,
            variant: ExpressiveVariant.filled,
            role: widget.confirmRole,
            onPressed: widget.onConfirm,
          ),
        ],
      ),
      ExpressiveDialogActionStyle.doubleStack => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExpressiveButton(
            label: resolvedConfirmLabel,
            variant: ExpressiveVariant.filled,
            role: widget.confirmRole,
            onPressed: widget.onConfirm,
          ),
          const SizedBox(height: 6),
          ExpressiveButton(
            label: resolvedDismissLabel,
            onPressed: widget.onDismiss,
          ),
        ],
      ),
      ExpressiveDialogActionStyle.singleIcon => ExpressiveIconButton(
        icon: HugeIcon(icon: widget.confirmIcon),
        sizePreset: ExpressiveIconButtonSize.standard,
        variant: ExpressiveVariant.filled,
        role: widget.confirmRole,
        onPressed: widget.onConfirm,
      ),
      ExpressiveDialogActionStyle.none => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = ExpressiveWearTheme.of(context);
    final hasIcon = widget.icon != null || widget.iconData != null;

    final bodyChildren = <Widget>[
      if (hasIcon) ...[
        IconTheme.merge(
          data: IconThemeData(color: scheme.primary, size: 28),
          child: widget.icon ?? Icon(widget.iconData),
        ),
        const SizedBox(height: 8),
      ],
      Text(
        widget.title,
        textAlign: TextAlign.center,
        style: tokens.typography.titleMedium.copyWith(color: scheme.onSurface),
      ),
      if (widget.message != null && widget.message!.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(
          widget.message!,
          textAlign: widget.bodyTextAlign,
          style: tokens.typography.bodyMedium.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
      if (widget.content != null) ...[
        const SizedBox(height: 10),
        widget.content!,
      ],
      if (widget.actionStyle != ExpressiveDialogActionStyle.none) ...[
        const SizedBox(height: 12),
        _buildActions(context),
      ],
    ];

    return Material(
      color: widget.backgroundColor ?? Colors.black,
      child: SafeArea(
        child: widget.scrollable
            ? ExpressiveScrollbar(
                controller: _controller,
                child: SingleChildScrollView(
                  controller: _controller,
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: bodyChildren,
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: bodyChildren,
                ),
              ),
      ),
    );
  }
}

/// Presents an [ExpressiveAlertDialog] as a full-screen Wear OS modal route.
Future<T?> showExpressiveDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: resolveExpressiveLocalizations(context).dialogBarrierLabel,
    barrierColor: Colors.black87,
    pageBuilder: (dialogContext, _, _) => builder(dialogContext),
  );
}
