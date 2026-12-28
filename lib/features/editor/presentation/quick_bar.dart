import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../document/domain/shot_document.dart';
import '../application/editor_controller.dart';

/// Tamanho e alinhamento da seleção, sempre à vista. A altura é fixa para a
/// imagem não mudar de lugar ao selecionar.
class QuickBar extends StatelessWidget {
  const QuickBar(this.controller, {super.key});
  final EditorController controller;

  @override
  Widget build(BuildContext context) => TextFieldTapRegion(
    // Ajustar o texto não encerra a digitação sobre a imagem.
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: ListenableBuilder(
          listenable: Listenable.merge([controller.live, controller.selected]),
          builder: _content,
        ),
      ),
    ),
  );

  Widget _content(BuildContext context, _) {
    final t = context.l10n;
    final c = controller;
    final layer = c.selectedLayer;
    final size = switch (layer) {
      final TextLayer x =>
        '${(x.fontSize * c.document.format.width).round()} px',
      final ScreenshotLayer s => '${(s.width * 100).round()}%',
      _ => null,
    };
    if (layer == null || (size == null && layer is! ShapeLayer)) {
      return Center(child: Text(t.quickHint, overflow: TextOverflow.ellipsis));
    }
    Widget action(
      String tip,
      IconData icon,
      ShotLayer Function(ShotLayer now) change,
    ) => IconButton(
      tooltip: tip,
      icon: Icon(icon),
      // Lê a camada na hora do toque: dois toques rápidos somam.
      onPressed: layer.locked
          ? null
          : () {
              final now = c.selectedLayer;
              if (now != null) c.applyLayer(change(now));
            },
    );
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            if (size != null) ...[
              action(t.sizeDown, Icons.remove, (l) => c.edit.stepped(l, -1)),
              Semantics(
                label: t.size,
                child: SizedBox(
                  width: 60,
                  child: Text(size, textAlign: TextAlign.center),
                ),
              ),
              action(t.sizeUp, Icons.add, (l) => c.edit.stepped(l, 1)),
              const SizedBox(width: 12),
            ],
            for (final (side, tip, icon) in [
              (TextAlignment.left, t.placeLeft, Icons.align_horizontal_left),
              (
                TextAlignment.center,
                t.placeCenter,
                Icons.align_horizontal_center,
              ),
              (TextAlignment.right, t.placeRight, Icons.align_horizontal_right),
            ])
              action(tip, icon, (l) => c.edit.placed(l, side)),
          ],
        ),
      ),
    );
  }
}
