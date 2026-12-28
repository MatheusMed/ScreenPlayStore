import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/shot_thumbnail.dart';
import '../../../core/geometry.dart';
import '../../../core/ids.dart';
import '../../document/domain/shot_document.dart';
import '../../projects/application/project_controller.dart';
import '../../projects/domain/item_review.dart';
import '../../projects/domain/project.dart';
import '../../projects/presentation/review_screen.dart';
import '../../render/shot_assets.dart';
import '../application/editor_controller.dart';
import 'editor_canvas.dart';
import 'inspector.dart';
import 'quick_bar.dart';

class EditorScreen extends StatelessWidget {
  const EditorScreen({required this.projectId, required this.itemId, super.key});
  final String projectId, itemId;

  @override
  Widget build(BuildContext context) => ProjectGate(
    id: projectId,
    builder: (context, _, project, controller) {
      final item = project.item(itemId);
      if (item?.document == null) {
        return Scaffold(
          appBar: AppBar(),
          body: Message(
            icon: Icons.broken_image_outlined,
            text: context.l10n.imageLoadFailed,
          ),
        );
      }
      return _Editor(
        key: ValueKey(itemId),
        project: project,
        item: item!,
        projectController: controller,
      );
    },
  );
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({
    required this.project,
    required this.item,
    required this.projectController,
    super.key,
  });

  final Project project;
  final ShotItem item;
  final ProjectController projectController;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  late final EditorController c;
  final _view = ValueNotifier(const ViewTransform());
  final _assets = MapShotAssets({});
  final _focus = FocusNode(debugLabel: 'editor');
  bool _comparing = false;

  /// Libera a saída depois de salvar ou de confirmar o descarte.
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    final measurer = ref.read(textMeasurerProvider);
    c = EditorController(
      widget.item.document!,
      measurer: measurer,
      review: (d) => reviewDocument(d, widget.item, measurer),
    );
    unawaited(
      _loadImages({
        ...c.document.assetIds,
        ...?widget.item.generated?.assetIds,
      }),
    );
  }

  Future<void> _loadImages(Set<String> ids) async {
    final missing = ids.difference(_assets.images.keys.toSet());
    if (missing.isEmpty) return;
    final loaded = await ref.read(previewImagesProvider).acquire(missing);
    if (!mounted) {
      loaded.dispose();
      return;
    }
    for (final MapEntry(:key, :value) in loaded.images.entries) {
      _assets.images.remove(key)?.dispose();
      _assets.images[key] = value;
    }
    c.repaintAll();
    if (loaded.images.length < missing.length) {
      showMessage(context, context.l10n.imageLoadFailed);
    }
  }

  @override
  void dispose() {
    c.dispose();
    _view.dispose();
    _focus.dispose();
    _assets.dispose();
    super.dispose();
  }

  void _close() {
    setState(() => _leaving = true);
    // A saída espera o PopScope ser atualizado.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.pop();
    });
  }

  void _save() {
    c.commit();
    widget.projectController.saveDocument(widget.item.id, c.document);
    _close();
  }

  Future<void> _askDiscard() async {
    final t = context.l10n;
    final ok = await confirm(
      context,
      title: t.discardTitle,
      body: t.discardBody,
      action: t.discard,
      cancel: t.keepEditing,
    );
    if (ok && mounted) _close();
  }

  Future<(String, int, int)?> _pickImage() async {
    try {
      final files = await ref
          .read(fileGatewayProvider)
          .pickImages(multiple: false);
      if (files.isEmpty) return null;
      final bytes = await files.first.read();
      final (id, check) = await widget.projectController.storeImage(bytes);
      if (check.error == null) {
        await _loadImages({id});
        return (id, check.width, check.height);
      }
    } on Object {
      // A mensagem abaixo cobre leitura e gravação.
    }
    if (mounted) showMessage(context, context.l10n.imageLoadFailed);
    return null;
  }

  Future<void> _replaceImage(ScreenshotLayer layer) async {
    final picked = await _pickImage();
    if (picked == null || !mounted) return;
    final (id, w, h) = picked;
    final current = c.document.screenshot(layer.id);
    if (current == null) return;
    // Desfoques e barra limpa pertenciam ao print antigo.
    final base = c.document.copyWith(
      layers: [
        for (final l in c.document.layers)
          if (!(l is BlurLayer && l.targetId == layer.id)) l,
      ],
    );
    c.apply(
      base.replaceLayer(
        current.copyWith(
          assetId: id,
          sourceWidth: w,
          sourceHeight: h,
          crop: NRect.full,
          statusBar: null,
        ),
      ),
    );
  }

  Future<void> _backgroundImage() async {
    final picked = await _pickImage();
    if (picked == null || !mounted) return;
    c.apply(
      c.document.copyWith(
        background: ShotBackground.image(assetId: picked.$1, dim: 0.35),
      ),
    );
  }

  void _addText() {
    final used = c.document.texts.map((t) => t.text).toSet();
    final text = [
      ...widget.item.phrases,
      widget.project.app.name,
    ].firstWhere((p) => !used.contains(p), orElse: () => widget.project.app.name);
    final model = c.document.texts.firstOrNull;
    c.add(
      TextLayer(
        id: newId(),
        text: text,
        rect: const NRect(0.1, 0.42, 0.8, 0.12),
        fontFamily: model?.fontFamily ?? 'Poppins',
        weight: model?.weight ?? 700,
        color: model?.color ?? 0xffffffff,
        fontSize: c.document.format.isPortrait ? 0.07 : 0.045,
        suggestions: widget.item.phrases,
      ),
    );
  }

  void _addShape(ShapeKind kind) {
    final k = c.document.format.aspect;
    c.add(
      ShapeLayer(
        id: newId(),
        kind: kind,
        rect: switch (kind) {
          ShapeKind.badge => NRect.centered(0.5, 0.5, 0.4, 0.1 * k),
          ShapeKind.line ||
          ShapeKind.arrow => NRect.centered(0.5, 0.5, 0.35, 0.1 * k),
          _ => NRect.centered(0.5, 0.5, 0.3, 0.3 * k),
        },
        color: kind == ShapeKind.badge ? 0xffffd54f : 0xffff5252,
        filled: kind == ShapeKind.badge,
        label: kind == ShapeKind.badge ? context.l10n.badgeDefault : '',
      ),
    );
  }

  void _addRegion({required bool blur}) {
    final shot = c.selectedLayer is ScreenshotLayer
        ? c.selectedLayer! as ScreenshotLayer
        : c.document.screenshots.lastOrNull;
    if (shot == null) return;
    final focus = widget.item.analysis?.focus ?? const NRect(0.1, 0.3, 0.8, 0.2);
    c.add(
      blur
          ? BlurLayer(
              id: newId(),
              targetId: shot.id,
              region: const NRect(0.2, 0.45, 0.6, 0.06),
            )
          : HighlightLayer(id: newId(), targetId: shot.id, region: focus),
    );
  }

  static bool _typing() {
    final context = FocusManager.instance.primaryFocus?.context;
    return context != null &&
        (context.widget is EditableText ||
            context.findAncestorWidgetOfExactType<EditableText>() != null);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    final command = keys.isControlPressed || keys.isMetaPressed;
    final key = e.logicalKey;
    if (command && key == LogicalKeyboardKey.keyS) {
      if (e is KeyDownEvent) _save();
      return KeyEventResult.handled;
    }
    // Dentro de um campo, as teclas pertencem ao texto.
    if (_typing()) return KeyEventResult.ignored;
    if (command && key == LogicalKeyboardKey.keyZ) {
      keys.isShiftPressed ? c.redo() : c.undo();
      return KeyEventResult.handled;
    }
    if (command && key == LogicalKeyboardKey.keyY) {
      c.redo();
      return KeyEventResult.handled;
    }
    if (c.selectedLayer == null) return KeyEventResult.ignored;
    if (key == LogicalKeyboardKey.delete ||
        key == LogicalKeyboardKey.backspace) {
      c.deleteSelected();
      return KeyEventResult.handled;
    }
    final step =
        c.document.format.width * (keys.isShiftPressed ? 0.02 : 0.0025);
    final (dx, dy) = switch (key) {
      LogicalKeyboardKey.arrowLeft => (-step, 0.0),
      LogicalKeyboardKey.arrowRight => (step, 0.0),
      LogicalKeyboardKey.arrowUp => (0.0, -step),
      LogicalKeyboardKey.arrowDown => (0.0, step),
      _ => (0.0, 0.0),
    };
    if (dx == 0 && dy == 0) return KeyEventResult.ignored;
    c.nudge(dx, dy);
    return KeyEventResult.handled;
  }

  void _zoom(double factor) {
    final v = _view.value;
    final scale = (v.scale * factor).clamp(0.5, 8.0);
    _view.value = ViewTransform(scale, v.offset * (scale / v.scale));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final index = widget.project.items.indexWhere(
      (i) => i.id == widget.item.id,
    );
    final generated = widget.item.generated;
    return ListenableBuilder(
      listenable: Listenable.merge([c.revision, c.dirty]),
      builder: (context, _) => PopScope(
        canPop: _leaving || !c.dirty.value,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_askDiscard());
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              t.editImage(index + 1),
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: t.undo,
                icon: const Icon(Icons.undo),
                onPressed: c.canUndo ? c.undo : null,
              ),
              IconButton(
                tooltip: t.redo,
                icon: const Icon(Icons.redo),
                onPressed: c.canRedo ? c.redo : null,
              ),
              PopupMenuButton<VoidCallback>(
                tooltip: t.moreOptions,
                onSelected: (f) => f(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () {
                      c.commit();
                      widget.projectController.applyStyleToAll(
                        widget.item.id,
                        c.document,
                      );
                      c.markSaved();
                      showMessage(context, t.styleApplied);
                    },
                    child: Text(t.applyStyleAll),
                  ),
                  if (generated != null)
                    PopupMenuItem(
                      value: () => c.apply(generated),
                      child: Text(t.restoreAuto),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FilledButton(onPressed: _save, child: Text(t.save)),
              ),
            ],
          ),
          body: Focus(
            focusNode: _focus,
            autofocus: true,
            onKeyEvent: _onKey,
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 840;
                final canvas = Column(
                  children: [
                    Expanded(
                      child: Listener(
                        // Clicar na imagem devolve o teclado ao editor.
                        onPointerDown: (_) {
                          if (!_typing()) _focus.requestFocus();
                        },
                        child: ColoredBox(
                          color: Theme.of(
                            context,
                          ).colorScheme.surfaceContainerHighest,
                          child: Semantics(
                            label: t.canvasLabel(index + 1),
                            child: EditorCanvas(
                              controller: c,
                              assets: _assets,
                              view: _view,
                              heroTag: shotHeroTag(widget.item.id),
                              shuttle: (_) => ShotThumbnail(c.document),
                              comparing: _comparing ? generated : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    QuickBar(c),
                    _toolbar(context, generated != null),
                  ],
                );
                final panel = Inspector(
                  controller: c,
                  analysis: widget.item.analysis,
                  onReplaceImage: _replaceImage,
                  onBackgroundImage: _backgroundImage,
                );
                return wide
                    ? Row(
                        children: [
                          Expanded(child: canvas),
                          SizedBox(width: 340, child: panel),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(flex: 11, child: canvas),
                          Expanded(
                            flex: 9,
                            child: Material(
                              color: Theme.of(context).colorScheme.surface,
                              child: panel,
                            ),
                          ),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _toolbar(BuildContext context, bool canCompare) {
    final t = context.l10n;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            MenuAnchor(
              builder: (_, menu, _) => TextButton.icon(
                onPressed: () => menu.isOpen ? menu.close() : menu.open(),
                icon: const Icon(Icons.add),
                label: Text(t.add),
              ),
              menuChildren: [
                MenuItemButton(onPressed: _addText, child: Text(t.layerText)),
                MenuItemButton(
                  onPressed: () => _addRegion(blur: false),
                  child: Text(t.layerHighlight),
                ),
                MenuItemButton(
                  onPressed: () => _addRegion(blur: true),
                  child: Text(t.layerBlur),
                ),
                for (final k in ShapeKind.values)
                  MenuItemButton(
                    onPressed: () => _addShape(k),
                    child: Text(shapeName(context, k)),
                  ),
              ],
            ),
            IconButton(
              tooltip: t.zoomOut,
              icon: const Icon(Icons.zoom_out),
              onPressed: () => _zoom(0.8),
            ),
            IconButton(
              tooltip: t.zoomFit,
              icon: const Icon(Icons.fit_screen_outlined),
              onPressed: () => _view.value = const ViewTransform(),
            ),
            IconButton(
              tooltip: t.zoomIn,
              icon: const Icon(Icons.zoom_in),
              onPressed: () => _zoom(1.25),
            ),
            if (canCompare)
              Listener(
                onPointerDown: (_) => setState(() => _comparing = true),
                onPointerUp: (_) => setState(() => _comparing = false),
                onPointerCancel: (_) => setState(() => _comparing = false),
                child: IconButton(
                  tooltip: t.compare,
                  isSelected: _comparing,
                  icon: const Icon(Icons.compare),
                  onPressed: () {},
                ),
              ),
          ],
        ),
      ),
    );
  }
}
