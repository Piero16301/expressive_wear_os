import 'package:expressive_wear_os/expressive_wear_os.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

/// Showcase of the Material 3 Expressive shapes library and Wear tile layout.
class ShapesAndTilesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    const sampleShapes = [
      ExpressiveShapeType.cookie9,
      ExpressiveShapeType.sunny,
      ExpressiveShapeType.clover4,
      ExpressiveShapeType.arch,
      ExpressiveShapeType.burst,
      ExpressiveShapeType.heart,
    ];
    return ExpressiveTileScaffold(
      contentPadding: const EdgeInsets.fromLTRB(14, 28, 14, 16),
      headerSpacing: 4,
      bottomSpacing: 4,
      header: const ExpressiveTileHeader(
        icon: HugeIcon(icon: HugeIcons.strokeRoundedSparkles),
        title: 'Shapes & Tiles',
      ),
      body: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  ExpressiveShapeContainer(shape: sampleShapes[i], size: 32),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 3; i < 6; i++) ...[
                  if (i > 3) const SizedBox(width: 8),
                  ExpressiveShapeContainer(shape: sampleShapes[i], size: 32),
                ],
              ],
            ),
          ],
        ),
      ),
      bottom: const ExpressiveBottomLabel(
        label: '35 M3E Shapes',
        value: 'Wear OS Kit',
      ),
    );
  }
}
