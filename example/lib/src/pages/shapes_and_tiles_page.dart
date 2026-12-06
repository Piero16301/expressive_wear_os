import 'package:expressive_wear_os/expressive_wear_os.dart';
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
      header: const ExpressiveTileHeader(
        iconData: Icons.auto_awesome,
        title: 'Shapes & Tiles',
      ),
      body: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          for (final s in sampleShapes)
            ExpressiveShapeContainer(shape: s, size: 38),
        ],
      ),
      bottom: const ExpressiveBottomLabel(
        label: '35 M3E Shapes',
        value: 'Wear OS Kit',
      ),
    );
  }
}
