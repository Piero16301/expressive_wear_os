import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of alert dialogs and confirmation / open-on-phone overlays.
class DialogsAndOverlaysPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExpressiveButton(
            label: 'Alert Dialog',
            iconData: Icons.help_outline,
            variant: ExpressiveVariant.filledVariant,
            onPressed: () async {
              var deleteSplits = true;
              var deleteGps = false;
              await showExpressiveDialog<void>(
                context,
                builder: (ctx) => StatefulBuilder(
                  builder: (ctx, setDialogState) => ExpressiveAlertDialog(
                    iconData: Icons.delete_outline,
                    title: 'Delete workout?',
                    message:
                        'This will permanently remove your 5K Morning Run '
                        'from your watch and synced health history. Scroll '
                        'with the crown to review all affected data.',
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ExpressiveCard(
                          child: ExpressiveBodyText(
                            'Distance: 5.02 km · Time: 24:18 · Avg HR: 156 bpm',
                            textAlign: TextAlign.center,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ExpressiveCheckboxButton(
                          label: 'Remove lap splits',
                          secondaryLabel: '5 recorded laps',
                          checked: deleteSplits,
                          onCheckedChange: (v) =>
                              setDialogState(() => deleteSplits = v),
                        ),
                        const SizedBox(height: 6),
                        ExpressiveCheckboxButton(
                          label: 'Clear GPS route',
                          secondaryLabel: '1.4 MB local cache',
                          checked: deleteGps,
                          onCheckedChange: (v) =>
                              setDialogState(() => deleteGps = v),
                        ),
                        const SizedBox(height: 6),
                        const ExpressiveCaptionText(
                          'This action cannot be undone once confirmed.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    onDismiss: () => Navigator.of(ctx).pop(),
                    onConfirm: () async {
                      Navigator.of(ctx).pop();
                      await showExpressiveConfirmation(
                        context,
                        text: 'Deleted',
                      );
                    },
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 6),
          ExpressiveButton(
            label: 'Success Overlay',
            iconData: Icons.check_circle_outline,
            onPressed: () => showExpressiveConfirmation(context, text: 'Sent'),
          ),
          const SizedBox(height: 6),
          ExpressiveButton(
            label: 'Open on Phone',
            iconData: Icons.phonelink_ring,
            variant: ExpressiveVariant.outlined,
            onPressed: () => showExpressiveOpenOnPhone(context),
          ),
        ],
      ),
    );
  }
}
