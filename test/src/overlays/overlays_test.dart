import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_helpers.dart';

void main() {
  group('Overlays & Dialogs', () {
    testWidgets('ExpressiveAlertDialog renders all action styles & scrolls', (
      tester,
    ) async {
      for (final style in ExpressiveDialogActionStyle.values) {
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveAlertDialog(
              iconData: Icons.info_outline,
              title: 'Title ${style.name}',
              message: 'Body message',
              actionStyle: style,
              scrollable: style == ExpressiveDialogActionStyle.doubleAngled,
              onConfirm: () {},
              onDismiss: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Title ${style.name}'), findsOneWidget);
      }
    });

    testWidgets('showExpressiveDialog opens and closes modal', (tester) async {
      await tester.pumpWidget(
        wrapWatchApp(
          Builder(
            builder: (context) => ExpressiveButton(
              label: 'Open',
              onPressed: () => showExpressiveDialog<void>(
                context,
                builder: (ctx) => ExpressiveAlertDialog(
                  title: 'Modal',
                  onConfirm: () => Navigator.of(ctx).pop(),
                  onDismiss: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Modal'), findsOneWidget);
      await tester.tap(findHugeIcon(HugeIcons.strokeRoundedTick01));
      await tester.pumpAndSettle();
      expect(find.text('Modal'), findsNothing);
    });

    testWidgets('Confirmation & OpenOnPhone overlays render all types', (
      tester,
    ) async {
      for (final type in ExpressiveConfirmationType.values) {
        await tester.pumpWidget(
          wrapWatchApp(
            ExpressiveConfirmationOverlay(
              key: ValueKey(type),
              type: type,
              text: 'Msg ${type.name}',
              autoDismissDuration: null,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(ExpressiveConfirmationOverlay), findsOneWidget);
      }

      // Custom IconData path on ExpressiveConfirmationOverlay.
      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressiveConfirmationOverlay(
            iconData: Icons.star,
            autoDismissDuration: null,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byIcon(Icons.star), findsOneWidget);

      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressiveAlertDialog(
            title: 'NoActions',
            content: Text('BodyContent'),
            actionStyle: ExpressiveDialogActionStyle.none,
          ),
        ),
      );
      expect(find.text('BodyContent'), findsOneWidget);

      await tester.pumpWidget(
        wrapWatchApp(
          const ExpressiveOpenOnPhoneOverlay(autoDismissDuration: null),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(findHugeIcon(HugeIcons.strokeRoundedSmartPhone01), findsOneWidget);
    });

    testWidgets('showExpressiveConfirmation & showExpressiveOpenOnPhone', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWatchApp(
          Builder(
            builder: (context) => Column(
              children: [
                ExpressiveButton(
                  label: 'Confirm',
                  onPressed: () => showExpressiveConfirmation(
                    context,
                    text: 'Done',
                    duration: const Duration(milliseconds: 150),
                  ),
                ),
                ExpressiveButton(
                  label: 'Phone',
                  onPressed: () => showExpressiveOpenOnPhone(
                    context,
                    duration: const Duration(milliseconds: 150),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Confirm'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(ExpressiveConfirmationOverlay), findsOneWidget);
      await tester.tap(find.byType(ExpressiveConfirmationOverlay));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));

      await tester.tap(find.text('Phone'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(ExpressiveOpenOnPhoneOverlay), findsOneWidget);
      await tester.tap(find.byType(ExpressiveOpenOnPhoneOverlay));
      await tester.pumpAndSettle(const Duration(milliseconds: 200));

      // ExpressiveDialogActionStyle.none & constrained ExpressiveTileScaffold.
      await tester.pumpWidget(
        wrapWatchApp(
          const Column(
            children: [
              SizedBox(
                height: 110,
                child: ExpressiveAlertDialog(
                  title: 'Info',
                  actionStyle: ExpressiveDialogActionStyle.none,
                ),
              ),
              SizedBox(
                height: 120,
                child: ExpressiveTileScaffold(
                  header: ExpressiveTileHeader(title: 'Tile'),
                  body: Text('Body'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Info'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
    });
  });
}
